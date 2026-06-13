using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.LECTURER
{
    public partial class RiskStudents : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

        private int UserID
        {
            get
            {
                return Convert.ToInt32(Session["UserID"]);
            }
        }

        private int LecturerID
        {
            get
            {
                if (ViewState["LecturerID"] == null)
                {
                    ViewState["LecturerID"] = GetLecturerID();
                }

                return Convert.ToInt32(ViewState["LecturerID"]);
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null ||
                Session["Role"].ToString() != "LECTURER")
            {
                Response.Redirect("~/PresentationLayer/LECTURER/LoginPage.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadCourses();
                LoadStatistics();
                LoadRiskStudents();
            }
        }

        private int GetLecturerID()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT lecturer_id
                    FROM LECTURER
                    WHERE user_id=@user_id", con);

                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();

                object result = cmd.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                {
                    return 0;
                }

                return Convert.ToInt32(result);
            }
        }

        private void LoadCourses()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlDataAdapter da = new SqlDataAdapter(@"
                    SELECT DISTINCT
                        c.course_id,
                        c.course_code + ' - ' + c.course_name AS course_display
                    FROM LECTURER_COURSE lc
                    INNER JOIN COURSE c
                        ON lc.course_id=c.course_id
                    WHERE lc.lecturer_id=@lecturer_id
                    AND c.is_active=1
                    ORDER BY course_display", con);

                da.SelectCommand.Parameters.AddWithValue("@lecturer_id", LecturerID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlCourse.DataSource = dt;
                ddlCourse.DataTextField = "course_display";
                ddlCourse.DataValueField = "course_id";
                ddlCourse.DataBind();

                ddlCourse.Items.Insert(0, new ListItem("All Courses", ""));
            }
        }

        private DataTable GetRiskTable()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT *
                    FROM
                    (
                        SELECT
                            s.student_id,
                            s.matric_number,
                            s.full_name,
                            c.course_id,
                            c.course_code,
                            s.cgpa,

                            ISNULL(
                                CAST(
                                    SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                    NULLIF(COUNT(a.attendance_id),0)
                                AS DECIMAL(5,2)),0
                            ) AS attendance_percentage,

                            ISNULL(MAX(cm.total_marks),100) AS total_marks,

                            CASE
                                WHEN
                                    ISNULL(
                                        CAST(
                                            SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                            NULLIF(COUNT(a.attendance_id),0)
                                        AS DECIMAL(5,2)),0
                                    ) < 70
                                    OR ISNULL(MAX(cm.total_marks),100) < 50
                                    OR s.cgpa < 2.00
                                THEN 'HIGH'

                                WHEN
                                    ISNULL(
                                        CAST(
                                            SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                            NULLIF(COUNT(a.attendance_id),0)
                                        AS DECIMAL(5,2)),0
                                    ) < 80
                                    OR ISNULL(MAX(cm.total_marks),100) < 60
                                    OR s.cgpa < 2.50
                                THEN 'MEDIUM'

                                ELSE 'LOW'
                            END AS risk_level,

                            CASE
                                WHEN
                                    ISNULL(
                                        CAST(
                                            SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                            NULLIF(COUNT(a.attendance_id),0)
                                        AS DECIMAL(5,2)),0
                                    ) < 70
                                THEN 'Low attendance'

                                WHEN ISNULL(MAX(cm.total_marks),100) < 50
                                THEN 'Low marks'

                                WHEN s.cgpa < 2.00
                                THEN 'Low CGPA'

                                WHEN
                                    ISNULL(
                                        CAST(
                                            SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                            NULLIF(COUNT(a.attendance_id),0)
                                        AS DECIMAL(5,2)),0
                                    ) < 80
                                THEN 'Attendance warning'

                                WHEN ISNULL(MAX(cm.total_marks),100) < 60
                                THEN 'Marks warning'

                                WHEN s.cgpa < 2.50
                                THEN 'CGPA warning'

                                ELSE 'Normal'
                            END AS risk_reason

                        FROM ENROLMENT e
                        INNER JOIN STUDENT s
                            ON e.student_id=s.student_id
                        INNER JOIN COURSE c
                            ON e.course_id=c.course_id
                        INNER JOIN LECTURER_COURSE lc
                            ON e.course_id=lc.course_id
                        LEFT JOIN ATTENDANCE a
                            ON e.enrolment_id=a.enrolment_id
                        LEFT JOIN COURSE_MARKS cm
                            ON e.enrolment_id=cm.enrolment_id

                        WHERE lc.lecturer_id=@lecturer_id
                        AND e.status='Approved'";

                if (!string.IsNullOrEmpty(ddlCourse.SelectedValue))
                {
                    q += " AND e.course_id=@course_id";
                }

                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    q += @"
                        AND
                        (
                            s.full_name LIKE '%' + @search + '%'
                            OR s.matric_number LIKE '%' + @search + '%'
                        )";
                }

                q += @"
                        GROUP BY
                            s.student_id,
                            s.matric_number,
                            s.full_name,
                            c.course_id,
                            c.course_code,
                            s.cgpa
                    ) x
                    WHERE x.risk_level IN ('HIGH','MEDIUM')";

                if (!string.IsNullOrEmpty(ddlRiskLevel.SelectedValue))
                {
                    q += " AND x.risk_level=@risk_level";
                }

                q += " ORDER BY x.risk_level DESC, x.full_name";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@lecturer_id", LecturerID);

                if (!string.IsNullOrEmpty(ddlCourse.SelectedValue))
                {
                    da.SelectCommand.Parameters.AddWithValue("@course_id", ddlCourse.SelectedValue);
                }

                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    da.SelectCommand.Parameters.AddWithValue("@search", txtSearch.Text.Trim());
                }

                if (!string.IsNullOrEmpty(ddlRiskLevel.SelectedValue))
                {
                    da.SelectCommand.Parameters.AddWithValue("@risk_level", ddlRiskLevel.SelectedValue);
                }

                DataTable dt = new DataTable();
                da.Fill(dt);

                return dt;
            }
        }

        private void LoadStatistics()
        {
            DataTable dt = GetRiskTable();

            lblTotalStudents.Text = dt.Rows.Count.ToString();

            int medium = 0;
            int high = 0;

            foreach (DataRow row in dt.Rows)
            {
                if (row["risk_level"].ToString() == "HIGH")
                {
                    high++;
                }

                if (row["risk_level"].ToString() == "MEDIUM")
                {
                    medium++;
                }
            }

            lblMediumRisk.Text = medium.ToString();
            lblHighRisk.Text = high.ToString();

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ACADEMIC_WARNING aw
                    INNER JOIN STUDENT s
                        ON aw.student_id=s.student_id
                    INNER JOIN ENROLMENT e
                        ON s.student_id=e.student_id
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id=lc.course_id
                    WHERE lc.lecturer_id=@lecturer_id", con);

                cmd.Parameters.AddWithValue("@lecturer_id", LecturerID);

                con.Open();

                lblWarnings.Text = cmd.ExecuteScalar().ToString();
            }
        }

        private void LoadRiskStudents()
        {
            DataTable dt = GetRiskTable();

            gvRiskStudents.DataSource = dt;
            gvRiskStudents.DataBind();

            if (dt.Rows.Count == 0)
            {
                lblMessage.Text = "No at-risk students found.";
                lblMessage.CssClass = "text-muted fw-bold mt-3 d-block";
            }
            else
            {
                lblMessage.Text = "";
            }
        }

        protected void ddlCourse_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadStatistics();
            LoadRiskStudents();
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadStatistics();
            LoadRiskStudents();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";

            if (ddlCourse.Items.Count > 0)
            {
                ddlCourse.SelectedIndex = 0;
            }

            if (ddlRiskLevel.Items.Count > 0)
            {
                ddlRiskLevel.SelectedIndex = 0;
            }

            LoadStatistics();
            LoadRiskStudents();
        }

        protected void btnWarning_Click(object sender, EventArgs e)
        {
            Button btn = (Button)sender;
            int studentID = Convert.ToInt32(btn.CommandArgument);

            if (!CanAccessStudent(studentID))
            {
                lblMessage.Text = "Access denied.";
                lblMessage.CssClass = "text-danger fw-bold mt-3 d-block";
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand duplicateCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ACADEMIC_WARNING
                    WHERE student_id=@student_id
                    AND status='Active'
                    AND warning_type='Academic Risk'", con);

                duplicateCmd.Parameters.AddWithValue("@student_id", studentID);

                int duplicate = Convert.ToInt32(duplicateCmd.ExecuteScalar());

                if (duplicate > 0)
                {
                    lblMessage.Text = "Active warning already exists for this student.";
                    lblMessage.CssClass = "text-warning fw-bold mt-3 d-block";
                    return;
                }

                decimal cgpa = GetStudentCgpa(con, studentID);
                decimal attendance = GetStudentAttendance(con, studentID);

                SqlCommand insertCmd = new SqlCommand(@"
                    INSERT INTO ACADEMIC_WARNING
                    (
                        student_id,
                        warning_type,
                        warning_message,
                        cgpa,
                        attendance_percentage,
                        status,
                        created_at
                    )
                    VALUES
                    (
                        @student_id,
                        'Academic Risk',
                        'Academic warning issued due to low attendance, marks or CGPA.',
                        @cgpa,
                        @attendance,
                        'Active',
                        GETDATE()
                    )", con);

                insertCmd.Parameters.AddWithValue("@student_id", studentID);
                insertCmd.Parameters.AddWithValue("@cgpa", cgpa);
                insertCmd.Parameters.AddWithValue("@attendance", attendance);

                insertCmd.ExecuteNonQuery();

                InsertNotification(
                    con,
                    studentID,
                    "Academic Warning",
                    "An academic warning has been issued. Please contact your lecturer.");
            }

            lblMessage.Text = "Academic warning issued successfully.";
            lblMessage.CssClass = "text-success fw-bold mt-3 d-block";

            LoadStatistics();
            LoadRiskStudents();
        }

        protected void btnNotify_Click(object sender, EventArgs e)
        {
            Button btn = (Button)sender;
            int studentID = Convert.ToInt32(btn.CommandArgument);

            if (!CanAccessStudent(studentID))
            {
                lblMessage.Text = "Access denied.";
                lblMessage.CssClass = "text-danger fw-bold mt-3 d-block";
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                InsertNotification(
                    con,
                    studentID,
                    "Academic Risk Alert",
                    "You have been identified as academically at risk. Please review your attendance and performance.");
            }

            lblMessage.Text = "Student notified successfully.";
            lblMessage.CssClass = "text-success fw-bold mt-3 d-block";
        }

        private bool CanAccessStudent(int studentID)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ENROLMENT e
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id=lc.course_id
                    WHERE e.student_id=@student_id
                    AND lc.lecturer_id=@lecturer_id
                    AND e.status='Approved'", con);

                cmd.Parameters.AddWithValue("@student_id", studentID);
                cmd.Parameters.AddWithValue("@lecturer_id", LecturerID);

                con.Open();

                return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
            }
        }

        private decimal GetStudentCgpa(SqlConnection con, int studentID)
        {
            SqlCommand cmd = new SqlCommand(@"
                SELECT ISNULL(cgpa,0)
                FROM STUDENT
                WHERE student_id=@student_id", con);

            cmd.Parameters.AddWithValue("@student_id", studentID);

            return Convert.ToDecimal(cmd.ExecuteScalar());
        }

        private decimal GetStudentAttendance(SqlConnection con, int studentID)
        {
            SqlCommand cmd = new SqlCommand(@"
                SELECT ISNULL(
                    CAST(
                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                        NULLIF(COUNT(a.attendance_id),0)
                    AS DECIMAL(5,2)),0)
                FROM ATTENDANCE a
                INNER JOIN ENROLMENT e
                    ON a.enrolment_id=e.enrolment_id
                INNER JOIN LECTURER_COURSE lc
                    ON e.course_id=lc.course_id
                WHERE e.student_id=@student_id
                AND lc.lecturer_id=@lecturer_id
                AND e.status='Approved'", con);

            cmd.Parameters.AddWithValue("@student_id", studentID);
            cmd.Parameters.AddWithValue("@lecturer_id", LecturerID);

            return Convert.ToDecimal(cmd.ExecuteScalar());
        }

        private void InsertNotification(
            SqlConnection con,
            int studentID,
            string type,
            string message)
        {
            SqlCommand userCmd = new SqlCommand(@"
                SELECT user_id
                FROM STUDENT
                WHERE student_id=@student_id", con);

            userCmd.Parameters.AddWithValue("@student_id", studentID);

            object userID = userCmd.ExecuteScalar();

            if (userID == null || userID == DBNull.Value)
            {
                return;
            }

            SqlCommand notifyCmd = new SqlCommand(@"
                INSERT INTO NOTIFICATION
                (
                    user_id,
                    type,
                    message,
                    is_read,
                    created_at
                )
                VALUES
                (
                    @user_id,
                    @type,
                    @message,
                    0,
                    GETDATE()
                )", con);

            notifyCmd.Parameters.AddWithValue("@user_id", userID);
            notifyCmd.Parameters.AddWithValue("@type", type);
            notifyCmd.Parameters.AddWithValue("@message", message);

            notifyCmd.ExecuteNonQuery();
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("~/PresentationLayer/LECTURER/LoginPage.aspx");
        }
    }
}