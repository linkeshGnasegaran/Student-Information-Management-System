using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.LECTURER
{
    public partial class CourseAnalytics : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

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

                if (ddlCourse.Items.Count > 0)
                {
                    LoadAnalytics();
                }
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

                cmd.Parameters.AddWithValue("@user_id",
                    Convert.ToInt32(Session["UserID"]));

                con.Open();

                object result = cmd.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                    return 0;

                return Convert.ToInt32(result);
            }
        }

        private void LoadCourses()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT
                    c.course_id,
                    c.course_code + ' - ' + c.course_name AS course_display
                FROM LECTURER_COURSE lc
                INNER JOIN COURSE c
                    ON lc.course_id=c.course_id
                WHERE lc.lecturer_id=@lecturer_id
                ORDER BY c.course_code";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@lecturer_id", LecturerID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlCourse.DataSource = dt;
                ddlCourse.DataTextField = "course_display";
                ddlCourse.DataValueField = "course_id";
                ddlCourse.DataBind();
            }
        }

        private void LoadAnalytics()
        {
            if (ddlCourse.Items.Count == 0)
                return;

            LoadSummaryCards();
            LoadGradeDistribution();
            LoadTopStudents();
            LoadRiskStudents();
            GenerateInsight();
        }

        private void LoadSummaryCards()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                int courseID =
                    Convert.ToInt32(ddlCourse.SelectedValue);

                lblTotalStudents.Text =
                    ExecuteScalar(con, @"
                    SELECT COUNT(*)
                    FROM ENROLMENT
                    WHERE course_id=@course_id
                    AND status='Approved'",
                    courseID).ToString();

                lblAverageMarks.Text =
                    Convert.ToDecimal(
                    ExecuteScalar(con, @"
                    SELECT ISNULL(AVG(total_marks),0)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id",
                    courseID))
                    .ToString("0.00");

                decimal passRate =
                    Convert.ToDecimal(
                    ExecuteScalar(con, @"
                    SELECT ISNULL(
                    CAST(
                        SUM(CASE WHEN total_marks >= 50 THEN 1 ELSE 0 END)
                        *100.0 /
                        NULLIF(COUNT(*),0)
                    AS DECIMAL(5,2)),0)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id",
                    courseID));

                lblPassRate.Text =
                    passRate.ToString("0.00") + "%";

                lblFailRate.Text =
                    (100 - passRate).ToString("0.00") + "%";

                lblHighestMark.Text =
                    Convert.ToDecimal(
                    ExecuteScalar(con, @"
                    SELECT ISNULL(MAX(total_marks),0)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id",
                    courseID))
                    .ToString("0.00");

                lblLowestMark.Text =
                    Convert.ToDecimal(
                    ExecuteScalar(con, @"
                    SELECT ISNULL(MIN(total_marks),0)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id",
                    courseID))
                    .ToString("0.00");

                lblAverageAttendance.Text =
                    Convert.ToDecimal(
                    ExecuteScalar(con, @"
                    SELECT ISNULL(
                    CAST(
                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END)
                        *100.0 /
                        NULLIF(COUNT(a.attendance_id),0)
                    AS DECIMAL(5,2)),0)
                    FROM ATTENDANCE a
                    INNER JOIN ENROLMENT e
                        ON a.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id",
                    courseID))
                    .ToString("0.00") + "%";

                lblRiskStudents.Text =
                    ExecuteScalar(con, @"
                    SELECT COUNT(*)
                    FROM
                    (
                        SELECT
                            s.student_id,
                            s.cgpa,
                            ISNULL(MAX(cm.total_marks),0) total_marks
                        FROM STUDENT s
                        INNER JOIN ENROLMENT e
                            ON s.student_id=e.student_id
                        LEFT JOIN COURSE_MARKS cm
                            ON e.enrolment_id=cm.enrolment_id
                        WHERE e.course_id=@course_id
                        GROUP BY s.student_id,s.cgpa
                    ) x
                    WHERE x.cgpa < 2.00
                    OR x.total_marks < 50",
                    courseID).ToString();
            }
        }

        private void LoadGradeDistribution()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT
                    grade,
                    COUNT(*) AS student_count,

                    CAST(
                        COUNT(*) * 100.0 /
                        NULLIF(
                            (
                                SELECT COUNT(*)
                                FROM COURSE_MARKS cm2
                                INNER JOIN ENROLMENT e2
                                    ON cm2.enrolment_id=e2.enrolment_id
                                WHERE e2.course_id=@course_id
                            ),0)
                    AS DECIMAL(5,2))
                    AS percentage

                FROM COURSE_MARKS cm
                INNER JOIN ENROLMENT e
                    ON cm.enrolment_id=e.enrolment_id

                WHERE e.course_id=@course_id

                GROUP BY grade

                ORDER BY grade DESC";

                SqlDataAdapter da =
                    new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue(
                    "@course_id",
                    ddlCourse.SelectedValue);

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvGradeDistribution.DataSource = dt;
                gvGradeDistribution.DataBind();
            }
        }

        private void LoadTopStudents()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT TOP 10
                    s.matric_number,
                    s.full_name,
                    cm.total_marks,
                    cm.grade

                FROM COURSE_MARKS cm

                INNER JOIN ENROLMENT e
                    ON cm.enrolment_id=e.enrolment_id

                INNER JOIN STUDENT s
                    ON e.student_id=s.student_id

                WHERE e.course_id=@course_id

                ORDER BY cm.total_marks DESC";

                SqlDataAdapter da =
                    new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue(
                    "@course_id",
                    ddlCourse.SelectedValue);

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvTopStudents.DataSource = dt;
                gvTopStudents.DataBind();
            }
        }

        private void LoadRiskStudents()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT
                    s.matric_number,
                    s.full_name,
                    s.cgpa,

                    ISNULL(MAX(cm.total_marks),0)
                    AS total_marks,

                    ISNULL(
                        CAST(
                            SUM(
                                CASE
                                    WHEN a.status='Present'
                                    THEN 1
                                    ELSE 0
                                END
                            ) *100.0 /
                            NULLIF(COUNT(a.attendance_id),0)
                        AS DECIMAL(5,2)),0)
                    AS attendance_percentage,

                    CASE
                        WHEN s.cgpa < 2.00
                            THEN 'Low CGPA'
                        WHEN ISNULL(MAX(cm.total_marks),0) < 50
                            THEN 'Low Marks'
                        ELSE 'Low Attendance'
                    END AS risk_reason,

                    CASE
                        WHEN s.cgpa < 2.00
                            OR ISNULL(MAX(cm.total_marks),0) < 50
                            THEN 'HIGH'
                        WHEN s.cgpa < 2.50
                            OR ISNULL(MAX(cm.total_marks),0) < 60
                            THEN 'MEDIUM'
                        ELSE 'LOW'
                    END AS risk_level

                FROM STUDENT s

                INNER JOIN ENROLMENT e
                    ON s.student_id=e.student_id

                LEFT JOIN COURSE_MARKS cm
                    ON e.enrolment_id=cm.enrolment_id

                LEFT JOIN ATTENDANCE a
                    ON e.enrolment_id=a.enrolment_id

                WHERE e.course_id=@course_id

                GROUP BY
                    s.matric_number,
                    s.full_name,
                    s.cgpa

                HAVING
                    s.cgpa < 2.50
                    OR ISNULL(MAX(cm.total_marks),0) < 60";

                SqlDataAdapter da =
                    new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue(
                    "@course_id",
                    ddlCourse.SelectedValue);

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvRiskAnalysis.DataSource = dt;
                gvRiskAnalysis.DataBind();
            }
        }

        private void GenerateInsight()
        {
            int risk =
                Convert.ToInt32(lblRiskStudents.Text);

            decimal pass =
                Convert.ToDecimal(
                lblPassRate.Text.Replace("%", ""));

            decimal attendance =
                Convert.ToDecimal(
                lblAverageAttendance.Text.Replace("%", ""));

            string insight = "";

            if (risk > 10)
            {
                insight +=
                    "Large number of at-risk students detected. ";
            }

            if (attendance < 75)
            {
                insight +=
                    "Attendance level is low. ";
            }

            if (pass < 70)
            {
                insight +=
                    "Pass rate is below expected level. ";
            }

            if (risk == 0 &&
                pass >= 80 &&
                attendance >= 80)
            {
                insight =
                    "Course performance is excellent. Students are progressing well.";
            }

            lblInsight.Text = insight;
        }

        private object ExecuteScalar(
            SqlConnection con,
            string query,
            int courseID)
        {
            SqlCommand cmd =
                new SqlCommand(query, con);

            cmd.Parameters.AddWithValue(
                "@course_id",
                courseID);

            object result =
                cmd.ExecuteScalar();

            if (result == null ||
                result == DBNull.Value)
            {
                return 0;
            }

            return result;
        }

        protected void ddlCourse_SelectedIndexChanged(
            object sender,
            EventArgs e)
        {
            LoadAnalytics();
        }

        protected void btnRefresh_Click(
            object sender,
            EventArgs e)
        {
            LoadAnalytics();
        }

        protected void btnCourseDetails_Click(
            object sender,
            EventArgs e)
        {
            Response.Redirect(
                "CourseDetails.aspx?course_id=" +
                ddlCourse.SelectedValue);
        }

        protected void btnLogout_Click(
            object sender,
            EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect(
                "~/PresentationLayer/LECTURER/LoginPage.aspx");
        }
    }
}