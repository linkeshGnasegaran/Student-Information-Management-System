using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.LECTURER
{
    public partial class MyStudents : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

        private int UserID
        {
            get { return Convert.ToInt32(Session["UserID"]); }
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
                LoadStudents();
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
                string q = @"
                    SELECT DISTINCT
                        c.course_id,
                        c.course_code + ' - ' + c.course_name AS course_display
                    FROM LECTURER_COURSE lc
                    INNER JOIN COURSE c
                        ON lc.course_id = c.course_id
                    WHERE lc.lecturer_id=@lecturer_id
                    AND c.is_active=1
                    ORDER BY course_display";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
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

        private void LoadStatistics()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand totalStudentsCmd = new SqlCommand(@"
                    SELECT COUNT(DISTINCT e.student_id)
                    FROM ENROLMENT e
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id=lc.course_id
                    WHERE lc.lecturer_id=@lecturer_id
                    AND e.status='Approved'", con);

                totalStudentsCmd.Parameters.AddWithValue("@lecturer_id", LecturerID);
                lblTotalStudents.Text = totalStudentsCmd.ExecuteScalar().ToString();

                SqlCommand coursesCmd = new SqlCommand(@"
                    SELECT COUNT(DISTINCT course_id)
                    FROM LECTURER_COURSE
                    WHERE lecturer_id=@lecturer_id", con);

                coursesCmd.Parameters.AddWithValue("@lecturer_id", LecturerID);
                lblAssignedCourses.Text = coursesCmd.ExecuteScalar().ToString();

                SqlCommand attendanceCmd = new SqlCommand(@"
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
                    WHERE lc.lecturer_id=@lecturer_id
                    AND e.status='Approved'", con);

                attendanceCmd.Parameters.AddWithValue("@lecturer_id", LecturerID);
                lblAverageAttendance.Text =
                    Convert.ToDecimal(attendanceCmd.ExecuteScalar()).ToString("0.00") + "%";

                SqlCommand riskCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM
                    (
                        SELECT
                            e.student_id,
                            ISNULL(
                                CAST(
                                    SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                    NULLIF(COUNT(a.attendance_id),0)
                                AS DECIMAL(5,2)),0
                            ) AS attendance_percentage,
                            ISNULL(MAX(cm.total_marks),100) AS total_marks
                        FROM ENROLMENT e
                        INNER JOIN LECTURER_COURSE lc
                            ON e.course_id=lc.course_id
                        LEFT JOIN ATTENDANCE a
                            ON e.enrolment_id=a.enrolment_id
                        LEFT JOIN COURSE_MARKS cm
                            ON e.enrolment_id=cm.enrolment_id
                        WHERE lc.lecturer_id=@lecturer_id
                        AND e.status='Approved'
                        GROUP BY e.student_id, e.course_id
                    ) x
                    WHERE x.attendance_percentage < 70
                    OR x.total_marks < 50", con);

                riskCmd.Parameters.AddWithValue("@lecturer_id", LecturerID);
                lblRiskStudents.Text = riskCmd.ExecuteScalar().ToString();
            }
        }

        private void LoadStudents()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        s.student_id,
                        s.matric_number,
                        s.full_name,
                        p.programme_name,
                        c.course_code,
                        c.course_name,
                        u.email,
                        s.phone_number,
                        s.cgpa,

                        ISNULL(
                            CAST(
                                SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                NULLIF(COUNT(a.attendance_id),0)
                            AS DECIMAL(5,2)),0
                        ) AS attendance_percentage,

                        ISNULL(MAX(cm.total_marks),0) AS total_marks,
                        ISNULL(MAX(cm.grade), '-') AS grade,

                        CASE
                            WHEN ISNULL(
                                CAST(
                                    SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                    NULLIF(COUNT(a.attendance_id),0)
                                AS DECIMAL(5,2)),0
                            ) < 70
                            OR ISNULL(MAX(cm.total_marks),100) < 50
                            OR s.cgpa < 2.00
                            THEN 'HIGH'

                            WHEN ISNULL(
                                CAST(
                                    SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                    NULLIF(COUNT(a.attendance_id),0)
                                AS DECIMAL(5,2)),0
                            ) < 80
                            OR ISNULL(MAX(cm.total_marks),100) < 60
                            OR s.cgpa < 2.50
                            THEN 'MEDIUM'

                            ELSE 'LOW'
                        END AS risk_level

                    FROM ENROLMENT e
                    INNER JOIN STUDENT s
                        ON e.student_id=s.student_id
                    INNER JOIN PROGRAMME p
                        ON s.programme_id=p.programme_id
                    INNER JOIN COURSE c
                        ON e.course_id=c.course_id
                    INNER JOIN [USER] u
                        ON s.user_id=u.user_id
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
                        OR u.email LIKE '%' + @search + '%'
                        OR p.programme_name LIKE '%' + @search + '%'
                        OR c.course_code LIKE '%' + @search + '%'
                        OR c.course_name LIKE '%' + @search + '%'
                    )";
                }

                q += @"
                    GROUP BY
                        s.student_id,
                        s.matric_number,
                        s.full_name,
                        p.programme_name,
                        c.course_code,
                        c.course_name,
                        u.email,
                        s.phone_number,
                        s.cgpa

                    HAVING
                    (
                        @risk = ''
                        OR
                        (
                            @risk = 'HIGH'
                            AND
                            (
                                ISNULL(
                                    CAST(
                                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                        NULLIF(COUNT(a.attendance_id),0)
                                    AS DECIMAL(5,2)),0
                                ) < 70
                                OR ISNULL(MAX(cm.total_marks),100) < 50
                                OR s.cgpa < 2.00
                            )
                        )
                        OR
                        (
                            @risk = 'MEDIUM'
                            AND
                            (
                                ISNULL(
                                    CAST(
                                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                        NULLIF(COUNT(a.attendance_id),0)
                                    AS DECIMAL(5,2)),0
                                ) >= 70
                                AND ISNULL(
                                    CAST(
                                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                        NULLIF(COUNT(a.attendance_id),0)
                                    AS DECIMAL(5,2)),0
                                ) < 80
                            )
                        )
                        OR
                        (
                            @risk = 'LOW'
                            AND
                            (
                                ISNULL(
                                    CAST(
                                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                        NULLIF(COUNT(a.attendance_id),0)
                                    AS DECIMAL(5,2)),0
                                ) >= 80
                                AND ISNULL(MAX(cm.total_marks),100) >= 60
                                AND s.cgpa >= 2.50
                            )
                        )
                    )

                    ORDER BY
                        c.course_code,
                        s.full_name";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@lecturer_id", LecturerID);
                da.SelectCommand.Parameters.AddWithValue("@risk", ddlRisk.SelectedValue);

                if (!string.IsNullOrEmpty(ddlCourse.SelectedValue))
                {
                    da.SelectCommand.Parameters.AddWithValue("@course_id", ddlCourse.SelectedValue);
                }

                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    da.SelectCommand.Parameters.AddWithValue("@search", txtSearch.Text.Trim());
                }

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvStudents.DataSource = dt;
                gvStudents.DataBind();

                if (dt.Rows.Count == 0)
                {
                    lblMessage.Text = "No students found.";
                    lblMessage.CssClass = "text-muted fw-bold";
                }
                else
                {
                    lblMessage.Text = "";
                }
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadStudents();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";

            if (ddlCourse.Items.Count > 0)
            {
                ddlCourse.SelectedIndex = 0;
            }

            if (ddlRisk.Items.Count > 0)
            {
                ddlRisk.SelectedIndex = 0;
            }

            LoadStudents();
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("~/PresentationLayer/LECTURER/LoginPage.aspx");
        }
    }
}