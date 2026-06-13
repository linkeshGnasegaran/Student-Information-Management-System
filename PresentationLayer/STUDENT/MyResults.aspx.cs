using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.STUDENT
{
    public partial class MyResults : System.Web.UI.Page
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
                LoadFilters();
                LoadResults();
                LoadGPAAndCGPA();
                CheckAcademicStanding();
            }
        }

        private void LoadFilters()
        {
            LoadAcademicYears();
            LoadSemesters();
        }

        private void LoadAcademicYears()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT DISTINCT
                        e.academic_year
                    FROM ENROLMENT e
                    INNER JOIN COURSE_MARKS cm
                        ON e.enrolment_id = cm.enrolment_id
                    WHERE e.student_id = @student_id
                    AND e.academic_year IS NOT NULL
                    ORDER BY e.academic_year DESC";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@student_id", StudentID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlAcademicYear.DataSource = dt;
                ddlAcademicYear.DataTextField = "academic_year";
                ddlAcademicYear.DataValueField = "academic_year";
                ddlAcademicYear.DataBind();

                ddlAcademicYear.Items.Insert(0, new ListItem("All Academic Years", ""));
            }
        }

        private void LoadSemesters()
        {
            ddlSemester.Items.Clear();

            ddlSemester.Items.Add(new ListItem("All Semesters", ""));
            ddlSemester.Items.Add(new ListItem("Semester 1", "Semester 1"));
            ddlSemester.Items.Add(new ListItem("Semester 2", "Semester 2"));
            ddlSemester.Items.Add(new ListItem("Semester 3", "Semester 3"));
            ddlSemester.Items.Add(new ListItem("Semester 4", "Semester 4"));
            ddlSemester.Items.Add(new ListItem("Semester 5", "Semester 5"));
            ddlSemester.Items.Add(new ListItem("Semester 6", "Semester 6"));
            ddlSemester.Items.Add(new ListItem("Semester 7", "Semester 7"));
            ddlSemester.Items.Add(new ListItem("Semester 8", "Semester 8"));
        }

        private DataTable GetResultData(bool applyFilter)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        e.academic_year,
                        e.semester,
                        c.course_code,
                        c.course_name,
                        c.credit_hours,
                        ISNULL(cm.coursework_marks, 0) AS coursework_marks,
                        ISNULL(cm.final_exam_marks, 0) AS final_exam_marks,
                        ISNULL(cm.total_marks, 0) AS total_marks,
                        ISNULL(cm.grade, 'N/A') AS grade,
                        ISNULL(cm.grade_point, 0) AS grade_point,
                        CAST(c.credit_hours * ISNULL(cm.grade_point, 0) AS DECIMAL(10,2)) AS quality_points
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id = e.enrolment_id
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    WHERE e.student_id = @student_id
                    AND e.status = 'Approved'
                    AND (@apply_filter = 0 OR @academic_year = '' OR e.academic_year = @academic_year)
                    AND (@apply_filter = 0 OR @semester = '' OR e.semester = @semester)
                    ORDER BY e.academic_year DESC, e.semester DESC, c.course_code";

                SqlDataAdapter da = new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue("@student_id", StudentID);
                da.SelectCommand.Parameters.AddWithValue("@apply_filter", applyFilter ? 1 : 0);
                da.SelectCommand.Parameters.AddWithValue("@academic_year", ddlAcademicYear.SelectedValue);
                da.SelectCommand.Parameters.AddWithValue("@semester", ddlSemester.SelectedValue);

                DataTable dt = new DataTable();
                da.Fill(dt);

                return dt;
            }
        }

        private void LoadResults()
        {
            DataTable dt = GetResultData(true);

            gvResults.DataSource = dt;
            gvResults.DataBind();

            gvBreakdown.DataSource = dt;
            gvBreakdown.DataBind();
        }

        private void LoadGPAAndCGPA()
        {
            DataTable selectedResults = GetResultData(true);
            DataTable allResults = GetResultData(false);

            decimal selectedGPA = CalculateGPA(selectedResults);
            decimal overallCGPA = CalculateGPA(allResults);

            lblGPA.Text = selectedGPA.ToString("0.00");
            lblCGPA.Text = overallCGPA.ToString("0.00");

            int creditsEarned = CalculateCreditsEarned(allResults);
            int failedSubjects = CalculateFailedSubjects(allResults);

            lblCreditsEarned.Text = creditsEarned.ToString();
            lblFailedSubjects.Text = failedSubjects.ToString();

            decimal totalQualityPoints = CalculateTotalQualityPoints(selectedResults);
            int totalCredits = CalculateTotalCredits(selectedResults);

            lblTotalQualityPoints.Text = totalQualityPoints.ToString("0.00");
            lblTotalCreditHours.Text = totalCredits.ToString();

            UpdateStudentCGPA(overallCGPA);
        }

        private decimal CalculateGPA(DataTable dt)
        {
            decimal totalQualityPoints = 0;
            int totalCredits = 0;

            foreach (DataRow row in dt.Rows)
            {
                int creditHours = Convert.ToInt32(row["credit_hours"]);
                decimal gradePoint = Convert.ToDecimal(row["grade_point"]);

                totalQualityPoints += creditHours * gradePoint;
                totalCredits += creditHours;
            }

            if (totalCredits == 0)
                return 0;

            return Math.Round(totalQualityPoints / totalCredits, 2);
        }

        private decimal CalculateTotalQualityPoints(DataTable dt)
        {
            decimal total = 0;

            foreach (DataRow row in dt.Rows)
            {
                total += Convert.ToDecimal(row["quality_points"]);
            }

            return total;
        }

        private int CalculateTotalCredits(DataTable dt)
        {
            int total = 0;

            foreach (DataRow row in dt.Rows)
            {
                total += Convert.ToInt32(row["credit_hours"]);
            }

            return total;
        }

        private int CalculateCreditsEarned(DataTable dt)
        {
            int total = 0;

            foreach (DataRow row in dt.Rows)
            {
                string grade = row["grade"].ToString();

                if (grade != "F" && grade != "N/A")
                {
                    total += Convert.ToInt32(row["credit_hours"]);
                }
            }

            return total;
        }

        private int CalculateFailedSubjects(DataTable dt)
        {
            int failed = 0;

            foreach (DataRow row in dt.Rows)
            {
                string grade = row["grade"].ToString();

                if (grade == "F")
                {
                    failed++;
                }
            }

            return failed;
        }

        private void CheckAcademicStanding()
        {
            decimal cgpa = 0;
            decimal.TryParse(lblCGPA.Text, out cgpa);

            pnlWarning.Visible = false;
            pnlDeanList.Visible = false;

            if (cgpa >= 3.50m)
            {
                lblStanding.Text = "Dean List";
                lblStanding.CssClass = "text-success";
                pnlDeanList.Visible = true;
            }
            else if (cgpa >= 2.00m)
            {
                lblStanding.Text = "Good Standing";
                lblStanding.CssClass = "text-success";
            }
            else if (cgpa > 0)
            {
                lblStanding.Text = "Academic Warning";
                lblStanding.CssClass = "text-danger";
                pnlWarning.Visible = true;

                CreateAcademicWarning(cgpa);
            }
            else
            {
                lblStanding.Text = "No Result";
                lblStanding.CssClass = "text-muted";
            }
        }

        private void CreateAcademicWarning(decimal cgpa)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand checkCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ACADEMIC_WARNING
                    WHERE student_id = @student_id
                    AND warning_type = 'Low CGPA'
                    AND status = 'Active'", con);

                checkCmd.Parameters.AddWithValue("@student_id", StudentID);

                int exists = Convert.ToInt32(checkCmd.ExecuteScalar());

                if (exists > 0)
                    return;

                SqlCommand insertCmd = new SqlCommand(@"
                    INSERT INTO ACADEMIC_WARNING
                    (
                        student_id,
                        warning_type,
                        warning_message,
                        cgpa,
                        status,
                        created_at
                    )
                    VALUES
                    (
                        @student_id,
                        'Low CGPA',
                        'Student CGPA is below 2.00.',
                        @cgpa,
                        'Active',
                        GETDATE()
                    )", con);

                insertCmd.Parameters.AddWithValue("@student_id", StudentID);
                insertCmd.Parameters.AddWithValue("@cgpa", cgpa);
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
                        'Academic Warning',
                        'Your CGPA is below 2.00. Please meet your lecturer or HOP.',
                        0,
                        GETDATE()
                    )", con);

                notifyCmd.Parameters.AddWithValue("@user_id", UserID);
                notifyCmd.ExecuteNonQuery();
            }
        }

        private void UpdateStudentCGPA(decimal cgpa)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    UPDATE STUDENT
                    SET cgpa = @cgpa
                    WHERE student_id = @student_id";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@cgpa", cgpa);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        protected void gvResults_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow)
                return;

            string grade = DataBinder.Eval(e.Row.DataItem, "grade").ToString();

            Label badge = e.Row.FindControl("lblResultStatus") as Label;

            if (badge == null)
                return;

            if (grade == "F")
            {
                badge.Text = "Fail";
                badge.CssClass = "result-status-fail";
            }
            else if (grade == "N/A")
            {
                badge.Text = "Pending";
                badge.CssClass = "result-status-warning";
            }
            else
            {
                badge.Text = "Pass";
                badge.CssClass = "result-status-pass";
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadResults();
            LoadGPAAndCGPA();
            CheckAcademicStanding();

            ShowSuccess("Results filtered successfully.");
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            ddlAcademicYear.SelectedIndex = 0;
            ddlSemester.SelectedIndex = 0;

            LoadResults();
            LoadGPAAndCGPA();
            CheckAcademicStanding();

            ShowSuccess("Result filters reset.");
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

        private void ShowSuccess(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "d-block text-success text-center fw-bold mb-3";
        }

        private void ShowError(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "d-block text-danger text-center fw-bold mb-3";
        }
    }
}