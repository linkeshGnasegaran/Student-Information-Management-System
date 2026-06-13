using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace Student_Information_Management_System.LECTURER
{
    public partial class MyCourses : System.Web.UI.Page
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
                LoadStatistics();
                LoadCourses();
            }
        }

        private int GetLecturerID()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT lecturer_id
                    FROM LECTURER
                    WHERE user_id = @user_id";

                SqlCommand cmd = new SqlCommand(q, con);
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

        private void LoadStatistics()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand courseCmd = new SqlCommand(@"
                    SELECT COUNT(DISTINCT lc.course_id)
                    FROM LECTURER_COURSE lc
                    INNER JOIN COURSE c
                        ON lc.course_id = c.course_id
                    WHERE lc.lecturer_id = @lecturer_id
                    AND c.is_active = 1", con);

                courseCmd.Parameters.AddWithValue("@lecturer_id", LecturerID);

                lblTotalCourses.Text =
                    courseCmd.ExecuteScalar().ToString();

                SqlCommand studentCmd = new SqlCommand(@"
                    SELECT COUNT(DISTINCT e.student_id)
                    FROM ENROLMENT e
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id = lc.course_id
                    WHERE lc.lecturer_id = @lecturer_id
                    AND e.status = 'Approved'", con);

                studentCmd.Parameters.AddWithValue("@lecturer_id", LecturerID);

                lblTotalStudents.Text =
                    studentCmd.ExecuteScalar().ToString();

                SqlCommand attendanceCmd = new SqlCommand(@"
                    SELECT ISNULL(
                        CAST(
                            SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) * 100.0 /
                            NULLIF(COUNT(a.attendance_id), 0)
                        AS DECIMAL(5,2)), 0)
                    FROM ATTENDANCE a
                    INNER JOIN ENROLMENT e
                        ON a.enrolment_id = e.enrolment_id
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id = lc.course_id
                    WHERE lc.lecturer_id = @lecturer_id
                    AND e.status = 'Approved'", con);

                attendanceCmd.Parameters.AddWithValue("@lecturer_id", LecturerID);

                lblAverageAttendance.Text =
                    Convert.ToDecimal(attendanceCmd.ExecuteScalar()).ToString("0.00") + "%";

                SqlCommand riskCourseCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM
                    (
                        SELECT
                            lc.course_id,

                            ISNULL(
                                CAST(
                                    SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) * 100.0 /
                                    NULLIF(COUNT(a.attendance_id), 0)
                                AS DECIMAL(5,2)), 0
                            ) AS attendance_percentage,

                            ISNULL(AVG(cm.total_marks), 100) AS average_marks

                        FROM LECTURER_COURSE lc
                        LEFT JOIN ENROLMENT e
                            ON lc.course_id = e.course_id
                            AND e.status = 'Approved'
                        LEFT JOIN ATTENDANCE a
                            ON e.enrolment_id = a.enrolment_id
                        LEFT JOIN COURSE_MARKS cm
                            ON e.enrolment_id = cm.enrolment_id
                        WHERE lc.lecturer_id = @lecturer_id
                        GROUP BY lc.course_id
                    ) x
                    WHERE x.attendance_percentage < 70
                    OR x.average_marks < 50", con);

                riskCourseCmd.Parameters.AddWithValue("@lecturer_id", LecturerID);

                lblRiskCourses.Text =
                    riskCourseCmd.ExecuteScalar().ToString();
            }
        }

        private void LoadCourses()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        c.course_id,
                        c.course_code,
                        c.course_name,
                        c.credit_hours,
                        lc.academic_year,
                        lc.semester,

                        COUNT(DISTINCT e.student_id) AS student_count,

                        ISNULL(
                            CAST(
                                SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) * 100.0 /
                                NULLIF(COUNT(a.attendance_id), 0)
                            AS DECIMAL(5,2)), 0
                        ) AS attendance_percentage,

                        ISNULL(AVG(cm.total_marks), 0) AS average_marks,

                        ISNULL(
                            CAST(
                                SUM(CASE WHEN cm.total_marks >= 50 THEN 1 ELSE 0 END) * 100.0 /
                                NULLIF(COUNT(cm.mark_id), 0)
                            AS DECIMAL(5,2)), 0
                        ) AS pass_rate,

                        (
                            SELECT COUNT(*)
                            FROM
                            (
                                SELECT
                                    e2.enrolment_id,
                                    ISNULL(
                                        CAST(
                                            SUM(CASE WHEN a2.status = 'Present' THEN 1 ELSE 0 END) * 100.0 /
                                            NULLIF(COUNT(a2.attendance_id), 0)
                                        AS DECIMAL(5,2)), 0
                                    ) AS student_attendance,
                                    ISNULL(MAX(cm2.total_marks), 100) AS student_marks
                                FROM ENROLMENT e2
                                LEFT JOIN ATTENDANCE a2
                                    ON e2.enrolment_id = a2.enrolment_id
                                LEFT JOIN COURSE_MARKS cm2
                                    ON e2.enrolment_id = cm2.enrolment_id
                                WHERE e2.course_id = c.course_id
                                AND e2.status = 'Approved'
                                GROUP BY e2.enrolment_id
                            ) r
                            WHERE r.student_attendance < 70
                            OR r.student_marks < 50
                        ) AS risk_students,

                        CASE
                            WHEN
                                ISNULL(
                                    CAST(
                                        SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) * 100.0 /
                                        NULLIF(COUNT(a.attendance_id), 0)
                                    AS DECIMAL(5,2)), 0
                                ) < 70
                                OR ISNULL(AVG(cm.total_marks), 100) < 50
                            THEN 'Critical'

                            WHEN
                                ISNULL(
                                    CAST(
                                        SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) * 100.0 /
                                        NULLIF(COUNT(a.attendance_id), 0)
                                    AS DECIMAL(5,2)), 0
                                ) < 80
                                OR ISNULL(AVG(cm.total_marks), 100) < 60
                            THEN 'Warning'

                            ELSE 'Healthy'
                        END AS course_status

                    FROM LECTURER_COURSE lc
                    INNER JOIN COURSE c
                        ON lc.course_id = c.course_id
                    LEFT JOIN ENROLMENT e
                        ON c.course_id = e.course_id
                        AND e.status = 'Approved'
                    LEFT JOIN ATTENDANCE a
                        ON e.enrolment_id = a.enrolment_id
                    LEFT JOIN COURSE_MARKS cm
                        ON e.enrolment_id = cm.enrolment_id

                    WHERE lc.lecturer_id = @lecturer_id
                    AND c.is_active = 1";

                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    q += @"
                    AND
                    (
                        c.course_code LIKE '%' + @search + '%'
                        OR c.course_name LIKE '%' + @search + '%'
                        OR lc.academic_year LIKE '%' + @search + '%'
                        OR lc.semester LIKE '%' + @search + '%'
                    )";
                }

                if (!string.IsNullOrWhiteSpace(ddlSemester.SelectedValue))
                {
                    q += @"
                    AND lc.semester = @semester";
                }

                q += @"
                    GROUP BY
                        c.course_id,
                        c.course_code,
                        c.course_name,
                        c.credit_hours,
                        lc.academic_year,
                        lc.semester

                    ORDER BY
                        lc.academic_year DESC,
                        lc.semester,
                        c.course_code";

                SqlDataAdapter da = new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue("@lecturer_id", LecturerID);

                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    da.SelectCommand.Parameters.AddWithValue("@search", txtSearch.Text.Trim());
                }

                if (!string.IsNullOrWhiteSpace(ddlSemester.SelectedValue))
                {
                    da.SelectCommand.Parameters.AddWithValue("@semester", ddlSemester.SelectedValue);
                }

                DataTable dt = new DataTable();
                da.Fill(dt);

                rptCourses.DataSource = dt;
                rptCourses.DataBind();

                if (dt.Rows.Count == 0)
                {
                    lblMessage.Text = "No assigned courses found.";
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
            LoadCourses();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";

            if (ddlSemester.Items.Count > 0)
            {
                ddlSemester.SelectedIndex = 0;
            }

            LoadCourses();
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("~/PresentationLayer/LECTURER/LoginPage.aspx");
        }
    }
}