using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace Student_Information_Management_System.LECTURER
{
    public partial class CourseDetails : System.Web.UI.Page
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

        private int CourseID
        {
            get
            {
                int id;
                if (Request.QueryString["course_id"] == null ||
                    !int.TryParse(Request.QueryString["course_id"], out id))
                {
                    return 0;
                }

                return id;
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

            if (CourseID == 0)
            {
                lblMessage.Text = "Invalid course selected.";
                lblMessage.CssClass = "text-danger fw-bold";
                return;
            }

            if (!IsPostBack)
            {
                if (!LecturerOwnsCourse())
                {
                    lblMessage.Text = "You are not assigned to this course.";
                    lblMessage.CssClass = "text-danger fw-bold";
                    return;
                }

                LoadCourseInfo();
                LoadCourseStatistics();
                LoadStudents();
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

        private bool LecturerOwnsCourse()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM LECTURER_COURSE
                    WHERE lecturer_id=@lecturer_id
                    AND course_id=@course_id", con);

                cmd.Parameters.AddWithValue("@lecturer_id", LecturerID);
                cmd.Parameters.AddWithValue("@course_id", CourseID);

                con.Open();

                return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
            }
        }

        private void LoadCourseInfo()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT TOP 1
                        c.course_code,
                        c.course_name,
                        c.credit_hours,
                        c.is_active,
                        lc.academic_year,
                        lc.semester
                    FROM LECTURER_COURSE lc
                    INNER JOIN COURSE c
                        ON lc.course_id = c.course_id
                    WHERE lc.lecturer_id=@lecturer_id
                    AND lc.course_id=@course_id", con);

                cmd.Parameters.AddWithValue("@lecturer_id", LecturerID);
                cmd.Parameters.AddWithValue("@course_id", CourseID);

                con.Open();

                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    lblCourseTitle.Text =
                        dr["course_code"] + " - " + dr["course_name"];

                    lblCourseCode.Text = dr["course_code"].ToString();
                    lblCourseName.Text = dr["course_name"].ToString();
                    lblCreditHours.Text = dr["credit_hours"].ToString();
                    lblAcademicYear.Text = dr["academic_year"].ToString();
                    lblSemester.Text = dr["semester"].ToString();

                    bool active = Convert.ToBoolean(dr["is_active"]);
                    lblCourseStatus.Text = active ? "Active" : "Inactive";
                    lblCourseStatus.CssClass = active
                        ? "badge-soft badge-good"
                        : "badge-soft badge-danger";
                }
            }
        }

        private void LoadCourseStatistics()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                lblTotalStudents.Text = ExecuteScalar(con, @"
                    SELECT COUNT(*)
                    FROM ENROLMENT
                    WHERE course_id=@course_id
                    AND status='Approved'").ToString();

                decimal avgAttendance = Convert.ToDecimal(ExecuteScalar(con, @"
                    SELECT ISNULL(
                        CAST(
                            SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                            NULLIF(COUNT(a.attendance_id),0)
                        AS DECIMAL(5,2)),0)
                    FROM ATTENDANCE a
                    INNER JOIN ENROLMENT e
                        ON a.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id
                    AND e.status='Approved'"));

                lblAvgAttendance.Text = avgAttendance.ToString("0.00") + "%";

                decimal avgMarks = Convert.ToDecimal(ExecuteScalar(con, @"
                    SELECT ISNULL(AVG(cm.total_marks),0)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id
                    AND e.status='Approved'"));

                lblAvgMarks.Text = avgMarks.ToString("0.00");

                decimal passRate = Convert.ToDecimal(ExecuteScalar(con, @"
                    SELECT ISNULL(
                        CAST(
                            SUM(CASE WHEN cm.total_marks >= 50 THEN 1 ELSE 0 END) * 100.0 /
                            NULLIF(COUNT(cm.mark_id),0)
                        AS DECIMAL(5,2)),0)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id
                    AND e.status='Approved'"));

                lblPassRate.Text = passRate.ToString("0.00") + "%";
                lblFailRate.Text = (100 - passRate).ToString("0.00") + "%";

                lblHighestMarks.Text =
                    Convert.ToDecimal(ExecuteScalar(con, @"
                    SELECT ISNULL(MAX(cm.total_marks),0)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id
                    AND e.status='Approved'")).ToString("0.00");

                lblLowestMarks.Text =
                    Convert.ToDecimal(ExecuteScalar(con, @"
                    SELECT ISNULL(MIN(cm.total_marks),0)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id
                    AND e.status='Approved'")).ToString("0.00");

                lblAttendanceAlerts.Text = ExecuteScalar(con, @"
                    SELECT COUNT(*)
                    FROM
                    (
                        SELECT
                            e.enrolment_id,
                            ISNULL(
                                CAST(
                                    SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                    NULLIF(COUNT(a.attendance_id),0)
                                AS DECIMAL(5,2)),0
                            ) AS attendance_percentage
                        FROM ENROLMENT e
                        LEFT JOIN ATTENDANCE a
                            ON e.enrolment_id=a.enrolment_id
                        WHERE e.course_id=@course_id
                        AND e.status='Approved'
                        GROUP BY e.enrolment_id
                    ) x
                    WHERE x.attendance_percentage < 70").ToString();

                lblAcademicAlerts.Text = ExecuteScalar(con, @"
                    SELECT COUNT(*)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id
                    AND e.status='Approved'
                    AND cm.total_marks < 50").ToString();

                lblRiskStudents.Text = ExecuteScalar(con, @"
                    SELECT COUNT(*)
                    FROM
                    (
                        SELECT
                            e.enrolment_id,
                            ISNULL(
                                CAST(
                                    SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                    NULLIF(COUNT(a.attendance_id),0)
                                AS DECIMAL(5,2)),0
                            ) AS attendance_percentage,
                            ISNULL(MAX(cm.total_marks),100) AS total_marks
                        FROM ENROLMENT e
                        LEFT JOIN ATTENDANCE a
                            ON e.enrolment_id=a.enrolment_id
                        LEFT JOIN COURSE_MARKS cm
                            ON e.enrolment_id=cm.enrolment_id
                        WHERE e.course_id=@course_id
                        AND e.status='Approved'
                        GROUP BY e.enrolment_id
                    ) x
                    WHERE x.attendance_percentage < 70
                    OR x.total_marks < 50").ToString();
            }
        }

        private object ExecuteScalar(SqlConnection con, string query)
        {
            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@course_id", CourseID);

            object result = cmd.ExecuteScalar();

            if (result == null || result == DBNull.Value)
            {
                return 0;
            }

            return result;
        }

        private void LoadStudents()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        s.matric_number,
                        s.full_name,
                        p.programme_name,
                        u.email,
                        s.phone_number,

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
                            THEN 'HIGH'

                            WHEN ISNULL(
                                CAST(
                                    SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                    NULLIF(COUNT(a.attendance_id),0)
                                AS DECIMAL(5,2)),0
                            ) < 80
                            OR ISNULL(MAX(cm.total_marks),100) < 60
                            THEN 'MEDIUM'

                            ELSE 'LOW'
                        END AS risk_level

                    FROM ENROLMENT e
                    INNER JOIN STUDENT s
                        ON e.student_id=s.student_id
                    INNER JOIN PROGRAMME p
                        ON s.programme_id=p.programme_id
                    INNER JOIN [USER] u
                        ON s.user_id=u.user_id
                    LEFT JOIN ATTENDANCE a
                        ON e.enrolment_id=a.enrolment_id
                    LEFT JOIN COURSE_MARKS cm
                        ON e.enrolment_id=cm.enrolment_id
                    WHERE e.course_id=@course_id
                    AND e.status='Approved'
                    GROUP BY
                        s.matric_number,
                        s.full_name,
                        p.programme_name,
                        u.email,
                        s.phone_number
                    ORDER BY s.full_name";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@course_id", CourseID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvStudents.DataSource = dt;
                gvStudents.DataBind();
            }
        }

        private void LoadRiskStudents()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT *
                    FROM
                    (
                        SELECT
                            s.matric_number,
                            s.full_name,

                            ISNULL(
                                CAST(
                                    SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                    NULLIF(COUNT(a.attendance_id),0)
                                AS DECIMAL(5,2)),0
                            ) AS attendance_percentage,

                            ISNULL(MAX(cm.total_marks),0) AS total_marks,

                            CASE
                                WHEN ISNULL(
                                    CAST(
                                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                        NULLIF(COUNT(a.attendance_id),0)
                                    AS DECIMAL(5,2)),0
                                ) < 70
                                AND ISNULL(MAX(cm.total_marks),100) < 50
                                THEN 'Low attendance and low marks'

                                WHEN ISNULL(
                                    CAST(
                                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                        NULLIF(COUNT(a.attendance_id),0)
                                    AS DECIMAL(5,2)),0
                                ) < 70
                                THEN 'Low attendance'

                                WHEN ISNULL(MAX(cm.total_marks),100) < 50
                                THEN 'Low marks'

                                ELSE 'Normal'
                            END AS risk_reason,

                            CASE
                                WHEN ISNULL(
                                    CAST(
                                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                        NULLIF(COUNT(a.attendance_id),0)
                                    AS DECIMAL(5,2)),0
                                ) < 70
                                OR ISNULL(MAX(cm.total_marks),100) < 50
                                THEN 'HIGH'
                                ELSE 'LOW'
                            END AS risk_level

                        FROM ENROLMENT e
                        INNER JOIN STUDENT s
                            ON e.student_id=s.student_id
                        LEFT JOIN ATTENDANCE a
                            ON e.enrolment_id=a.enrolment_id
                        LEFT JOIN COURSE_MARKS cm
                            ON e.enrolment_id=cm.enrolment_id
                        WHERE e.course_id=@course_id
                        AND e.status='Approved'
                        GROUP BY
                            s.matric_number,
                            s.full_name
                    ) x
                    WHERE x.risk_level='HIGH'
                    ORDER BY x.full_name";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@course_id", CourseID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvRiskStudents.DataSource = dt;
                gvRiskStudents.DataBind();
            }
        }

        protected void btnAttendance_Click(object sender, EventArgs e)
        {
            Response.Redirect("Attendance.aspx?course_id=" + CourseID);
        }

        protected void btnGrades_Click(object sender, EventArgs e)
        {
            Response.Redirect("GradeManagement.aspx?course_id=" + CourseID);
        }

        protected void btnAnalytics_Click(object sender, EventArgs e)
        {
            Response.Redirect("CourseAnalytics.aspx?course_id=" + CourseID);
        }

        protected void btnAnnouncement_Click(object sender, EventArgs e)
        {
            Response.Redirect("Announcements.aspx");
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("~/PresentationLayer/LECTURER/LoginPage.aspx");
        }
    }
}