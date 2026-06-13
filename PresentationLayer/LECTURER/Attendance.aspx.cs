using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.LECTURER
{
    public partial class Attendance : System.Web.UI.Page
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
                txtClassDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                LoadCourses();
                LoadAttendance();
                LoadStatistics();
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
                    return 0;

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
                    WHERE lc.lecturer_id = @lecturer_id
                    AND c.is_active = 1
                    ORDER BY course_display";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@lecturer_id", LecturerID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlCourse.DataSource = dt;
                ddlCourse.DataTextField = "course_display";
                ddlCourse.DataValueField = "course_id";
                ddlCourse.DataBind();

                if (dt.Rows.Count == 0)
                {
                    lblMessage.Text = "No courses assigned to you.";
                    lblMessage.CssClass = "text-warning fw-bold";
                }
            }
        }

        private void LoadStatistics()
        {
            if (ddlCourse.Items.Count == 0 || string.IsNullOrEmpty(ddlCourse.SelectedValue))
                return;

            DateTime classDate;
            if (!DateTime.TryParse(txtClassDate.Text, out classDate))
                classDate = DateTime.Today;

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand totalCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ENROLMENT
                    WHERE course_id=@course_id
                    AND status='Approved'", con);

                totalCmd.Parameters.AddWithValue("@course_id", ddlCourse.SelectedValue);
                int totalStudents = Convert.ToInt32(totalCmd.ExecuteScalar());
                lblTotalStudents.Text = totalStudents.ToString();

                SqlCommand presentCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ATTENDANCE a
                    INNER JOIN ENROLMENT e
                        ON a.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id
                    AND e.status='Approved'
                    AND a.class_date=@class_date
                    AND a.status='Present'", con);

                presentCmd.Parameters.AddWithValue("@course_id", ddlCourse.SelectedValue);
                presentCmd.Parameters.AddWithValue("@class_date", classDate);
                int present = Convert.ToInt32(presentCmd.ExecuteScalar());
                lblPresentToday.Text = present.ToString();

                SqlCommand absentCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ATTENDANCE a
                    INNER JOIN ENROLMENT e
                        ON a.enrolment_id=e.enrolment_id
                    WHERE e.course_id=@course_id
                    AND e.status='Approved'
                    AND a.class_date=@class_date
                    AND a.status='Absent'", con);

                absentCmd.Parameters.AddWithValue("@course_id", ddlCourse.SelectedValue);
                absentCmd.Parameters.AddWithValue("@class_date", classDate);
                int absent = Convert.ToInt32(absentCmd.ExecuteScalar());
                lblAbsentToday.Text = absent.ToString();

                decimal rate = totalStudents > 0
                    ? (present * 100m / totalStudents)
                    : 0m;

                lblAttendanceRate.Text = rate.ToString("0.00") + "%";
            }
        }

        private void LoadAttendance()
        {
            if (ddlCourse.Items.Count == 0 || string.IsNullOrEmpty(ddlCourse.SelectedValue))
            {
                gvAttendance.DataSource = null;
                gvAttendance.DataBind();
                return;
            }

            DateTime classDate;
            if (!DateTime.TryParse(txtClassDate.Text, out classDate))
                classDate = DateTime.Today;

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        e.enrolment_id,
                        s.matric_number,
                        s.full_name,
                        p.programme_name,

                        ISNULL(
                            CAST(
                                SUM(CASE WHEN a_all.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                NULLIF(COUNT(a_all.attendance_id),0)
                            AS DECIMAL(5,2)),0
                        ) AS attendance_percentage,

                        ISNULL(MAX(a_today.status),'Present') AS today_status,
                        ISNULL(MAX(a_today.remarks),'') AS remarks

                    FROM ENROLMENT e
                    INNER JOIN STUDENT s
                        ON e.student_id=s.student_id
                    INNER JOIN PROGRAMME p
                        ON s.programme_id=p.programme_id
                    LEFT JOIN ATTENDANCE a_all
                        ON e.enrolment_id=a_all.enrolment_id
                    LEFT JOIN ATTENDANCE a_today
                        ON e.enrolment_id=a_today.enrolment_id
                        AND a_today.class_date=@class_date
                    WHERE e.course_id=@course_id
                    AND e.status='Approved'";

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
                        e.enrolment_id,
                        s.matric_number,
                        s.full_name,
                        p.programme_name
                    ORDER BY s.full_name";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@course_id", ddlCourse.SelectedValue);
                da.SelectCommand.Parameters.AddWithValue("@class_date", classDate);

                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    da.SelectCommand.Parameters.AddWithValue("@search", txtSearch.Text.Trim());
                }

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvAttendance.DataSource = dt;
                gvAttendance.DataBind();
            }
        }

        protected void ddlCourse_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadAttendance();
            LoadStatistics();
        }

        protected void txtClassDate_TextChanged(object sender, EventArgs e)
        {
            LoadAttendance();
            LoadStatistics();
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadAttendance();
            LoadStatistics();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            txtClassDate.Text = DateTime.Today.ToString("yyyy-MM-dd");

            LoadAttendance();
            LoadStatistics();
        }

        protected void btnMarkAllPresent_Click(object sender, EventArgs e)
        {
            SetAllDropdownStatus("Present");
        }

        protected void btnMarkAllAbsent_Click(object sender, EventArgs e)
        {
            SetAllDropdownStatus("Absent");
        }

        private void SetAllDropdownStatus(string status)
        {
            foreach (GridViewRow row in gvAttendance.Rows)
            {
                DropDownList ddlStatus =
                    row.FindControl("ddlStatus") as DropDownList;

                if (ddlStatus != null &&
                    ddlStatus.Items.FindByValue(status) != null)
                {
                    ddlStatus.SelectedValue = status;
                }
            }

            lblMessage.Text = "All visible students marked as " + status + ". Click Save Attendance to store.";
            lblMessage.CssClass = "text-primary fw-bold";
        }

        protected void btnSaveAll_Click(object sender, EventArgs e)
        {
            if (gvAttendance.Rows.Count == 0)
            {
                lblMessage.Text = "No students to save.";
                lblMessage.CssClass = "text-warning fw-bold";
                return;
            }

            DateTime classDate;
            if (!DateTime.TryParse(txtClassDate.Text, out classDate))
            {
                lblMessage.Text = "Please select a valid class date.";
                lblMessage.CssClass = "text-danger fw-bold";
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                foreach (GridViewRow row in gvAttendance.Rows)
                {
                    int enrolmentID =
                        Convert.ToInt32(gvAttendance.DataKeys[row.RowIndex].Value);

                    DropDownList ddlStatus =
                        row.FindControl("ddlStatus") as DropDownList;

                    TextBox txtRemarks =
                        row.FindControl("txtRemarks") as TextBox;

                    string status = ddlStatus != null
                        ? ddlStatus.SelectedValue
                        : "Present";

                    string remarks = txtRemarks != null
                        ? txtRemarks.Text.Trim()
                        : "";

                    SqlCommand checkCmd = new SqlCommand(@"
                        SELECT attendance_id
                        FROM ATTENDANCE
                        WHERE enrolment_id=@enrolment_id
                        AND class_date=@class_date", con);

                    checkCmd.Parameters.AddWithValue("@enrolment_id", enrolmentID);
                    checkCmd.Parameters.AddWithValue("@class_date", classDate);

                    object existingID = checkCmd.ExecuteScalar();

                    if (existingID == null || existingID == DBNull.Value)
                    {
                        SqlCommand insertCmd = new SqlCommand(@"
                            INSERT INTO ATTENDANCE
                            (
                                enrolment_id,
                                lecturer_id,
                                class_date,
                                status,
                                remarks
                            )
                            VALUES
                            (
                                @enrolment_id,
                                @lecturer_id,
                                @class_date,
                                @status,
                                @remarks
                            )", con);

                        insertCmd.Parameters.AddWithValue("@enrolment_id", enrolmentID);
                        insertCmd.Parameters.AddWithValue("@lecturer_id", LecturerID);
                        insertCmd.Parameters.AddWithValue("@class_date", classDate);
                        insertCmd.Parameters.AddWithValue("@status", status);
                        insertCmd.Parameters.AddWithValue("@remarks", remarks);

                        insertCmd.ExecuteNonQuery();
                    }
                    else
                    {
                        SqlCommand updateCmd = new SqlCommand(@"
                            UPDATE ATTENDANCE
                            SET
                                lecturer_id=@lecturer_id,
                                status=@status,
                                remarks=@remarks
                            WHERE attendance_id=@attendance_id", con);

                        updateCmd.Parameters.AddWithValue("@lecturer_id", LecturerID);
                        updateCmd.Parameters.AddWithValue("@status", status);
                        updateCmd.Parameters.AddWithValue("@remarks", remarks);
                        updateCmd.Parameters.AddWithValue("@attendance_id", existingID);

                        updateCmd.ExecuteNonQuery();
                    }
                }
            }

            lblMessage.Text = "Attendance saved successfully.";
            lblMessage.CssClass = "text-success fw-bold";

            LoadAttendance();
            LoadStatistics();
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("~/PresentationLayer/LECTURER/LoginPage.aspx");
        }
    }
}