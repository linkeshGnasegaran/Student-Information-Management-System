using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.STUDENT
{
    public partial class MyAttendance : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

        private int StudentID
        {
            get { return Convert.ToInt32(Session["StudentID"]); }
        }

        private int UserID
        {
            get { return Convert.ToInt32(Session["UserID"]); }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null ||
                Session["Role"].ToString() != "STUDENT")
            {
                Response.Redirect("LoginPage.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadCourseDropdown();
                LoadCards();
                LoadSummary();
                LoadDetails();
                CheckAttendanceWarning();
            }
        }

        private void LoadCourseDropdown()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT DISTINCT
                        c.course_id,
                        c.course_code + ' - ' + c.course_name AS course_display
                    FROM ENROLMENT e
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    WHERE e.student_id = @student_id
                    AND e.status = 'Approved'
                    ORDER BY course_display";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@student_id", StudentID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlCourse.DataSource = dt;
                ddlCourse.DataTextField = "course_display";
                ddlCourse.DataValueField = "course_id";
                ddlCourse.DataBind();

                ddlCourse.Items.Insert(0, new ListItem("All Courses", ""));
            }
        }

        private void LoadCards()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand cmd = new SqlCommand(@"
                    SELECT
                        COUNT(*) AS total_classes,

                        SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) AS present_count,

                        SUM(CASE WHEN a.status = 'Absent' THEN 1 ELSE 0 END) AS absent_count,

                        COUNT(DISTINCT e.course_id) AS course_count,

                        ISNULL(
                            CAST(
                                SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END)
                                * 100.0 / NULLIF(COUNT(*), 0)
                            AS DECIMAL(5,2)), 0
                        ) AS attendance_percentage
                    FROM ATTENDANCE a
                    INNER JOIN ENROLMENT e
                        ON a.enrolment_id = e.enrolment_id
                    WHERE e.student_id = @student_id", con);

                cmd.Parameters.AddWithValue("@student_id", StudentID);

                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    lblPresent.Text = dr["present_count"] == DBNull.Value ? "0" : dr["present_count"].ToString();
                    lblAbsent.Text = dr["absent_count"] == DBNull.Value ? "0" : dr["absent_count"].ToString();
                    lblCourses.Text = dr["course_count"] == DBNull.Value ? "0" : dr["course_count"].ToString();

                    decimal percentage =
                        dr["attendance_percentage"] == DBNull.Value
                        ? 0
                        : Convert.ToDecimal(dr["attendance_percentage"]);

                    lblOverallAttendance.Text = percentage.ToString("0.00") + "%";
                }
            }
        }

        private void LoadSummary()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        c.course_code,
                        c.course_name,

                        COUNT(a.attendance_id) AS total_classes,

                        SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) AS present_count,

                        SUM(CASE WHEN a.status = 'Absent' THEN 1 ELSE 0 END) AS absent_count,

                        SUM(CASE WHEN a.status = 'Late' THEN 1 ELSE 0 END) AS late_count,

                        ISNULL(
                            CAST(
                                SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END)
                                * 100.0 / NULLIF(COUNT(a.attendance_id), 0)
                            AS DECIMAL(5,2)), 0
                        ) AS attendance_percentage

                    FROM ENROLMENT e

                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id

                    LEFT JOIN ATTENDANCE a
                        ON e.enrolment_id = a.enrolment_id

                    WHERE e.student_id = @student_id
                    AND e.status = 'Approved'
                    AND (@course_id = '' OR c.course_id = @course_id)

                    GROUP BY
                        c.course_code,
                        c.course_name

                    ORDER BY
                        c.course_code";

                SqlDataAdapter da = new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue("@student_id", StudentID);
                da.SelectCommand.Parameters.AddWithValue("@course_id", ddlCourse.SelectedValue);

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvSummary.DataSource = dt;
                gvSummary.DataBind();
            }
        }

        private void LoadDetails()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        a.class_date,
                        c.course_code,
                        c.course_name,
                        l.full_name AS lecturer_name,
                        a.status,
                        ISNULL(a.remarks, '') AS remarks
                    FROM ATTENDANCE a

                    INNER JOIN ENROLMENT e
                        ON a.enrolment_id = e.enrolment_id

                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id

                    INNER JOIN LECTURER l
                        ON a.lecturer_id = l.lecturer_id

                    WHERE e.student_id = @student_id
                    AND (@course_id = '' OR c.course_id = @course_id)
                    AND (@from_date = '' OR a.class_date >= @from_date)
                    AND (@to_date = '' OR a.class_date <= @to_date)

                    ORDER BY
                        a.class_date DESC,
                        c.course_code";

                SqlDataAdapter da = new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue("@student_id", StudentID);
                da.SelectCommand.Parameters.AddWithValue("@course_id", ddlCourse.SelectedValue);
                da.SelectCommand.Parameters.AddWithValue("@from_date", txtFromDate.Text.Trim());
                da.SelectCommand.Parameters.AddWithValue("@to_date", txtToDate.Text.Trim());

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvDetails.DataSource = dt;
                gvDetails.DataBind();
            }
        }

        private void CheckAttendanceWarning()
        {
            string text = lblOverallAttendance.Text.Replace("%", "");
            decimal attendance = 0;

            decimal.TryParse(text, out attendance);

            if (attendance > 0 && attendance < 75)
            {
                pnlWarning.Visible = true;
                pnlGood.Visible = false;

                CreateOrUpdateAcademicWarning(attendance);
            }
            else if (attendance >= 75)
            {
                pnlWarning.Visible = false;
                pnlGood.Visible = true;
            }
            else
            {
                pnlWarning.Visible = false;
                pnlGood.Visible = false;
            }
        }

        private void CreateOrUpdateAcademicWarning(decimal attendance)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand existsCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ACADEMIC_WARNING
                    WHERE student_id = @student_id
                    AND warning_type = 'Low Attendance'
                    AND status = 'Active'", con);

                existsCmd.Parameters.AddWithValue("@student_id", StudentID);

                int exists = Convert.ToInt32(existsCmd.ExecuteScalar());

                if (exists > 0)
                    return;

                SqlCommand insertCmd = new SqlCommand(@"
                    INSERT INTO ACADEMIC_WARNING
                    (
                        student_id,
                        warning_type,
                        warning_message,
                        attendance_percentage,
                        status,
                        created_at
                    )
                    VALUES
                    (
                        @student_id,
                        'Low Attendance',
                        'Student attendance is below 75%.',
                        @attendance,
                        'Active',
                        GETDATE()
                    )", con);

                insertCmd.Parameters.AddWithValue("@student_id", StudentID);
                insertCmd.Parameters.AddWithValue("@attendance", attendance);
                insertCmd.ExecuteNonQuery();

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
                        'Attendance Warning',
                        'Your attendance is below 75%. Please contact your lecturer or HOP.',
                        0,
                        GETDATE()
                    )", con);

                notifyCmd.Parameters.AddWithValue("@user_id", UserID);
                notifyCmd.ExecuteNonQuery();
            }
        }

        protected void gvSummary_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow)
                return;

            decimal percentage =
                Convert.ToDecimal(DataBinder.Eval(e.Row.DataItem, "attendance_percentage"));

            Label badge = e.Row.FindControl("lblStatusBadge") as Label;

            if (badge == null)
                return;

            if (percentage >= 90)
            {
                badge.Text = "Excellent";
                badge.CssClass = "status-active";
            }
            else if (percentage >= 75)
            {
                badge.Text = "Good";
                badge.CssClass = "status-active";
            }
            else if (percentage >= 60)
            {
                badge.Text = "Warning";
                badge.CssClass = "pill";
            }
            else
            {
                badge.Text = "At Risk";
                badge.CssClass = "status-inactive";
            }
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            LoadCards();
            LoadSummary();
            LoadDetails();
            CheckAttendanceWarning();

            ShowSuccess("Attendance records filtered successfully.");
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            ddlCourse.SelectedIndex = 0;
            txtFromDate.Text = "";
            txtToDate.Text = "";

            LoadCards();
            LoadSummary();
            LoadDetails();
            CheckAttendanceWarning();

            ShowSuccess("Attendance filters reset.");
        }

        protected void btnDashboard_Click(object sender, EventArgs e)
        {
            Response.Redirect("StudentDashboard.aspx");
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("LoginPage.aspx");
        }

        private void ShowError(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "d-block text-danger text-center fw-bold mb-3";
        }

        private void ShowSuccess(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "d-block text-success text-center fw-bold mb-3";
        }
    }
}