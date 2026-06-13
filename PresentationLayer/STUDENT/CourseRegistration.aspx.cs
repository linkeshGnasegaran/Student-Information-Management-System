using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.Student
{
    public partial class CourseRegistration : System.Web.UI.Page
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

        private const int MAX_CREDIT_HOURS = 18;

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
                LoadSummary();
                LoadAvailableCourses();
                LoadRegisteredCourses();
            }
        }

        private void LoadSummary()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand registeredCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ENROLMENT
                    WHERE student_id = @student_id
                    AND status IN ('Pending','Approved')", con);

                registeredCmd.Parameters.AddWithValue("@student_id", StudentID);
                lblRegisteredCourses.Text = registeredCmd.ExecuteScalar().ToString();

                SqlCommand pendingCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ENROLMENT
                    WHERE student_id = @student_id
                    AND status = 'Pending'", con);

                pendingCmd.Parameters.AddWithValue("@student_id", StudentID);
                lblPendingCourses.Text = pendingCmd.ExecuteScalar().ToString();

                SqlCommand creditCmd = new SqlCommand(@"
                    SELECT ISNULL(SUM(c.credit_hours), 0)
                    FROM ENROLMENT e
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    WHERE e.student_id = @student_id
                    AND e.status IN ('Pending','Approved')", con);

                creditCmd.Parameters.AddWithValue("@student_id", StudentID);
                lblCreditHours.Text = creditCmd.ExecuteScalar().ToString();
            }
        }

        private void LoadAvailableCourses()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        c.course_id,
                        c.course_code,
                        c.course_name,
                        c.credit_hours,
                        c.semester,
                        c.max_students -
                        (
                            SELECT COUNT(*)
                            FROM ENROLMENT e
                            WHERE e.course_id = c.course_id
                            AND e.status IN ('Pending','Approved')
                        ) AS available_seats
                    FROM COURSE c
                    INNER JOIN STUDENT s
                        ON c.programme_id = s.programme_id
                    WHERE s.student_id = @student_id
                    AND c.is_active = 1
                    AND
                    (
                        @semester = ''
                        OR c.semester = @semester
                    )
                    AND
                    (
                        @search = ''
                        OR c.course_code LIKE '%' + @search + '%'
                        OR c.course_name LIKE '%' + @search + '%'
                    )
                    AND c.course_id NOT IN
                    (
                        SELECT course_id
                        FROM ENROLMENT
                        WHERE student_id = @student_id
                        AND status IN ('Pending','Approved')
                    )
                    ORDER BY c.semester, c.course_code";

                SqlDataAdapter da = new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue("@student_id", StudentID);
                da.SelectCommand.Parameters.AddWithValue("@semester", ddlSemester.SelectedValue);
                da.SelectCommand.Parameters.AddWithValue("@search", txtSearch.Text.Trim());

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvAvailableCourses.DataSource = dt;
                gvAvailableCourses.DataBind();
            }
        }

        private void LoadRegisteredCourses()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        e.enrolment_id,
                        c.course_code,
                        c.course_name,
                        c.credit_hours,
                        c.semester,
                        e.academic_year,
                        e.status
                    FROM ENROLMENT e
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    WHERE e.student_id = @student_id
                    ORDER BY e.enrol_date DESC";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@student_id", StudentID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvRegisteredCourses.DataSource = dt;
                gvRegisteredCourses.DataBind();
            }
        }

        protected void gvAvailableCourses_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "RegisterCourse")
            {
                int rowIndex = Convert.ToInt32(e.CommandArgument);
                int courseId = Convert.ToInt32(gvAvailableCourses.DataKeys[rowIndex].Value);

                RegisterCourse(courseId);
            }
        }

        private void RegisterCourse(int courseId)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand duplicateCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ENROLMENT
                    WHERE student_id = @student_id
                    AND course_id = @course_id
                    AND status IN ('Pending','Approved')", con);

                duplicateCmd.Parameters.AddWithValue("@student_id", StudentID);
                duplicateCmd.Parameters.AddWithValue("@course_id", courseId);

                int duplicate = Convert.ToInt32(duplicateCmd.ExecuteScalar());

                if (duplicate > 0)
                {
                    ShowError("You have already registered this course.");
                    return;
                }

                SqlCommand creditCmd = new SqlCommand(@"
                    SELECT ISNULL(SUM(c.credit_hours), 0)
                    FROM ENROLMENT e
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    WHERE e.student_id = @student_id
                    AND e.status IN ('Pending','Approved')", con);

                creditCmd.Parameters.AddWithValue("@student_id", StudentID);

                int currentCredits = Convert.ToInt32(creditCmd.ExecuteScalar());

                SqlCommand newCourseCreditCmd = new SqlCommand(@"
                    SELECT credit_hours
                    FROM COURSE
                    WHERE course_id = @course_id", con);

                newCourseCreditCmd.Parameters.AddWithValue("@course_id", courseId);

                int newCredits = Convert.ToInt32(newCourseCreditCmd.ExecuteScalar());

                if (currentCredits + newCredits > MAX_CREDIT_HOURS)
                {
                    ShowError("Maximum credit hours exceeded. You can register up to 18 credit hours only.");
                    return;
                }

                SqlCommand seatCmd = new SqlCommand(@"
                    SELECT
                        c.max_students -
                        (
                            SELECT COUNT(*)
                            FROM ENROLMENT e
                            WHERE e.course_id = c.course_id
                            AND e.status IN ('Pending','Approved')
                        )
                    FROM COURSE c
                    WHERE c.course_id = @course_id", con);

                seatCmd.Parameters.AddWithValue("@course_id", courseId);

                int seatsLeft = Convert.ToInt32(seatCmd.ExecuteScalar());

                if (seatsLeft <= 0)
                {
                    ShowError("This course is already full.");
                    return;
                }

                SqlCommand calendarCmd = new SqlCommand(@"
                    SELECT TOP 1
                        calendar_id,
                        academic_year,
                        semester
                    FROM ACADEMIC_CALENDAR
                    WHERE status = 'Active'
                    ORDER BY calendar_id DESC", con);

                SqlDataReader dr = calendarCmd.ExecuteReader();

                if (!dr.Read())
                {
                    dr.Close();
                    ShowError("No active academic calendar found. Please contact HOP.");
                    return;
                }

                int calendarId = Convert.ToInt32(dr["calendar_id"]);
                string academicYear = dr["academic_year"].ToString();
                string semester = dr["semester"].ToString();

                dr.Close();

                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    SqlCommand insertCmd = new SqlCommand(@"
                        INSERT INTO ENROLMENT
                        (
                            student_id,
                            course_id,
                            calendar_id,
                            semester,
                            academic_year,
                            enrol_date,
                            status
                        )
                        VALUES
                        (
                            @student_id,
                            @course_id,
                            @calendar_id,
                            @semester,
                            @academic_year,
                            GETDATE(),
                            'Pending'
                        )", con, tx);

                    insertCmd.Parameters.AddWithValue("@student_id", StudentID);
                    insertCmd.Parameters.AddWithValue("@course_id", courseId);
                    insertCmd.Parameters.AddWithValue("@calendar_id", calendarId);
                    insertCmd.Parameters.AddWithValue("@semester", semester);
                    insertCmd.Parameters.AddWithValue("@academic_year", academicYear);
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
                            'Course Registration',
                            'Your course registration request has been submitted and is pending HOP approval.',
                            0,
                            GETDATE()
                        )", con, tx);

                    notifyCmd.Parameters.AddWithValue("@user_id", UserID);
                    notifyCmd.ExecuteNonQuery();

                    SqlCommand logCmd = new SqlCommand(@"
                        INSERT INTO TRANSACTION_LOG
                        (
                            user_id,
                            action_type,
                            table_name,
                            record_id,
                            description,
                            created_at
                        )
                        VALUES
                        (
                            @user_id,
                            'REGISTER_COURSE',
                            'ENROLMENT',
                            @course_id,
                            'Student submitted course registration request.',
                            GETDATE()
                        )", con, tx);

                    logCmd.Parameters.AddWithValue("@user_id", UserID);
                    logCmd.Parameters.AddWithValue("@course_id", courseId);
                    logCmd.ExecuteNonQuery();

                    tx.Commit();

                    ShowSuccess("Course registration submitted successfully. Status: Pending approval.");

                    LoadSummary();
                    LoadAvailableCourses();
                    LoadRegisteredCourses();
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError("Registration failed: " + ex.Message);
                }
            }
        }

        protected void gvRegisteredCourses_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "DropCourse")
            {
                int rowIndex = Convert.ToInt32(e.CommandArgument);
                int enrolmentId = Convert.ToInt32(gvRegisteredCourses.DataKeys[rowIndex]["enrolment_id"]);
                string status = gvRegisteredCourses.DataKeys[rowIndex]["status"].ToString();

                DropCourse(enrolmentId, status);
            }
        }

        private void DropCourse(int enrolmentId, string status)
        {
            if (status != "Pending")
            {
                ShowError("Only pending course registrations can be dropped. Approved courses require HOP approval.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    SqlCommand deleteCmd = new SqlCommand(@"
                        DELETE FROM ENROLMENT
                        WHERE enrolment_id = @enrolment_id
                        AND student_id = @student_id
                        AND status = 'Pending'", con, tx);

                    deleteCmd.Parameters.AddWithValue("@enrolment_id", enrolmentId);
                    deleteCmd.Parameters.AddWithValue("@student_id", StudentID);

                    int rows = deleteCmd.ExecuteNonQuery();

                    if (rows == 0)
                    {
                        tx.Rollback();
                        ShowError("Unable to drop this course.");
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
                            'Course Drop',
                            'Your pending course registration has been dropped successfully.',
                            0,
                            GETDATE()
                        )", con, tx);

                    notifyCmd.Parameters.AddWithValue("@user_id", UserID);
                    notifyCmd.ExecuteNonQuery();

                    SqlCommand logCmd = new SqlCommand(@"
                        INSERT INTO TRANSACTION_LOG
                        (
                            user_id,
                            action_type,
                            table_name,
                            record_id,
                            description,
                            created_at
                        )
                        VALUES
                        (
                            @user_id,
                            'DROP_COURSE',
                            'ENROLMENT',
                            @enrolment_id,
                            'Student dropped pending course registration.',
                            GETDATE()
                        )", con, tx);

                    logCmd.Parameters.AddWithValue("@user_id", UserID);
                    logCmd.Parameters.AddWithValue("@enrolment_id", enrolmentId);
                    logCmd.ExecuteNonQuery();

                    tx.Commit();

                    ShowSuccess("Course dropped successfully.");

                    LoadSummary();
                    LoadAvailableCourses();
                    LoadRegisteredCourses();
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError("Drop course failed: " + ex.Message);
                }
            }
        }

        protected void gvRegisteredCourses_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow)
                return;

            string status = DataBinder.Eval(e.Row.DataItem, "status").ToString();

            Button btnDrop = e.Row.FindControl("btnDrop") as Button;

            if (btnDrop != null && status != "Pending")
            {
                btnDrop.Enabled = false;
                btnDrop.Text = "Locked";
                btnDrop.CssClass = "btn btn-ios-light btn-sm";
            }
        }

        protected void ddlSemester_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadAvailableCourses();
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadAvailableCourses();
        }

        protected void btnRefresh_Click(object sender, EventArgs e)
        {
            ddlSemester.SelectedIndex = 0;
            txtSearch.Text = "";

            LoadSummary();
            LoadAvailableCourses();
            LoadRegisteredCourses();

            ShowSuccess("Course list refreshed.");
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