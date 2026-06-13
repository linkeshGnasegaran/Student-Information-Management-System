using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace Student_Information_Management_System.STUDENT
{
    public partial class PerformanceReport : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

        private const int REQUIRED_GRADUATION_CREDITS = 120;

        private int StudentID
        {
            get
            {
                return Convert.ToInt32(Session["StudentID"]);
            }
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
                LoadAnalytics();
                LoadWarnings();
            }
        }

        private void LoadAnalytics()
        {
            decimal cgpa = GetCGPA();
            decimal attendance = GetAttendancePercentage();
            decimal passRate = GetPassRate();

            int creditsEarned = GetCreditsEarned();
            int failedSubjects = GetFailedSubjects();

            lblCGPA.Text = cgpa.ToString("0.00");
            lblAttendance.Text = attendance.ToString("0.00") + "%";
            lblPassRate.Text = passRate.ToString("0.00") + "%";
            lblCreditsEarned.Text = creditsEarned.ToString();
            lblFailedSubjects.Text = failedSubjects.ToString();

            decimal healthScore =
                ((cgpa / 4.00m) * 100m * 0.50m) +
                (attendance * 0.30m) +
                (passRate * 0.20m);

            if (healthScore > 100)
            {
                healthScore = 100;
            }

            lblHealthScore.Text = healthScore.ToString("0");

            if (healthScore >= 85)
            {
                lblHealthStatus.Text = "Excellent";
                lblHealthStatus.CssClass = "text-success fw-bold";
            }
            else if (healthScore >= 70)
            {
                lblHealthStatus.Text = "Good";
                lblHealthStatus.CssClass = "text-primary fw-bold";
            }
            else if (healthScore >= 50)
            {
                lblHealthStatus.Text = "Average";
                lblHealthStatus.CssClass = "text-warning fw-bold";
            }
            else
            {
                lblHealthStatus.Text = "Critical";
                lblHealthStatus.CssClass = "text-danger fw-bold";
            }

            LoadRiskLevel(cgpa, attendance, failedSubjects);
            LoadStrongestSubject();
            LoadWeakestSubject();
            LoadGraduationProgress(creditsEarned);
            GenerateRecommendation(cgpa, attendance, passRate, failedSubjects);
        }

        private decimal GetCGPA()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT ISNULL(cgpa, 0)
                    FROM STUDENT
                    WHERE student_id = @student_id";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();

                object result = cmd.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                {
                    return 0;
                }

                return Convert.ToDecimal(result);
            }
        }

        private decimal GetAttendancePercentage()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        ISNULL(
                            CAST(
                                SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END)
                                * 100.0 / NULLIF(COUNT(*), 0)
                            AS DECIMAL(5,2)), 0
                        )
                    FROM ATTENDANCE a
                    INNER JOIN ENROLMENT e
                        ON a.enrolment_id = e.enrolment_id
                    WHERE e.student_id = @student_id";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();

                object result = cmd.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                {
                    return 0;
                }

                return Convert.ToDecimal(result);
            }
        }

        private decimal GetPassRate()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        ISNULL(
                            CAST(
                                SUM(CASE WHEN cm.grade <> 'F' THEN 1 ELSE 0 END)
                                * 100.0 / NULLIF(COUNT(*), 0)
                            AS DECIMAL(5,2)), 0
                        )
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id = e.enrolment_id
                    WHERE e.student_id = @student_id
                    AND cm.grade IS NOT NULL";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();

                object result = cmd.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                {
                    return 0;
                }

                return Convert.ToDecimal(result);
            }
        }

        private int GetCreditsEarned()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT ISNULL(SUM(c.credit_hours), 0)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id = e.enrolment_id
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    WHERE e.student_id = @student_id
                    AND cm.grade IS NOT NULL
                    AND cm.grade <> 'F'";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();

                object result = cmd.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                {
                    return 0;
                }

                return Convert.ToInt32(result);
            }
        }

        private int GetFailedSubjects()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT COUNT(*)
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id = e.enrolment_id
                    WHERE e.student_id = @student_id
                    AND cm.grade = 'F'";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();

                return Convert.ToInt32(cmd.ExecuteScalar());
            }
        }

        private void LoadRiskLevel(decimal cgpa, decimal attendance, int failedSubjects)
        {
            int riskPoints = 0;

            if (cgpa > 0 && cgpa < 2.00m)
            {
                riskPoints += 2;
            }
            else if (cgpa >= 2.00m && cgpa < 2.50m)
            {
                riskPoints += 1;
            }

            if (attendance > 0 && attendance < 75)
            {
                riskPoints += 2;
            }
            else if (attendance >= 75 && attendance < 85)
            {
                riskPoints += 1;
            }

            if (failedSubjects >= 2)
            {
                riskPoints += 2;
            }
            else if (failedSubjects == 1)
            {
                riskPoints += 1;
            }

            if (riskPoints >= 4)
            {
                lblRiskLevel.Text = "High";
                lblRiskLevel.CssClass = "risk-high";
                CreateAcademicWarning(cgpa, attendance, "High Risk");
            }
            else if (riskPoints >= 2)
            {
                lblRiskLevel.Text = "Medium";
                lblRiskLevel.CssClass = "risk-medium";
            }
            else
            {
                lblRiskLevel.Text = "Low";
                lblRiskLevel.CssClass = "risk-low";
            }
        }

        private void LoadStrongestSubject()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT TOP 1
                        c.course_code + ' - ' + c.course_name AS subject_name
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id = e.enrolment_id
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    WHERE e.student_id = @student_id
                    AND cm.total_marks IS NOT NULL
                    ORDER BY cm.total_marks DESC";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();

                object result = cmd.ExecuteScalar();

                lblStrongestSubject.Text =
                    result == null || result == DBNull.Value
                    ? "No Data"
                    : result.ToString();
            }
        }

        private void LoadWeakestSubject()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT TOP 1
                        c.course_code + ' - ' + c.course_name AS subject_name
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id = e.enrolment_id
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    WHERE e.student_id = @student_id
                    AND cm.total_marks IS NOT NULL
                    ORDER BY cm.total_marks ASC";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();

                object result = cmd.ExecuteScalar();

                lblWeakestSubject.Text =
                    result == null || result == DBNull.Value
                    ? "No Data"
                    : result.ToString();
            }
        }

        private void LoadGraduationProgress(int creditsEarned)
        {
            decimal progress =
                REQUIRED_GRADUATION_CREDITS == 0
                ? 0
                : (creditsEarned * 100m) / REQUIRED_GRADUATION_CREDITS;

            if (progress > 100)
            {
                progress = 100;
            }

            lblGraduationProgress.Text = progress.ToString("0");
            pnlGraduationProgress.Style["width"] = progress.ToString("0") + "%";
        }

        private void GenerateRecommendation(
            decimal cgpa,
            decimal attendance,
            decimal passRate,
            int failedSubjects)
        {
            string recommendation = "";

            if (cgpa == 0 && attendance == 0 && passRate == 0)
            {
                recommendation =
                    "No academic analytics are available yet. Once your attendance and results are recorded, the system will generate personalised recommendations.";
            }
            else if (cgpa < 2.00m && cgpa > 0)
            {
                recommendation =
                    "Your CGPA is below the minimum good-standing level. Meet your academic advisor, reduce unnecessary course load, and focus on failed or low-scoring subjects.";
            }
            else if (attendance < 75m && attendance > 0)
            {
                recommendation =
                    "Your attendance is below 75%. Improve class attendance immediately to avoid academic warning and possible course restrictions.";
            }
            else if (failedSubjects >= 2)
            {
                recommendation =
                    "You have multiple failed subjects. Consider retaking failed courses first before registering heavier advanced courses.";
            }
            else if (passRate < 70m && passRate > 0)
            {
                recommendation =
                    "Your pass rate needs improvement. Focus on coursework preparation, revision plans, and lecturer consultation.";
            }
            else if (cgpa >= 3.50m && attendance >= 85m)
            {
                recommendation =
                    "Excellent performance. You are on a strong academic path. Maintain consistent attendance and consider taking advanced elective subjects.";
            }
            else
            {
                recommendation =
                    "Your academic status is stable. Continue maintaining attendance, submit coursework on time, and monitor your GPA each semester.";
            }

            lblRecommendation.Text = recommendation;
        }

        private void LoadWarnings()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        warning_type,
                        warning_message,
                        cgpa,
                        attendance_percentage,
                        status,
                        created_at
                    FROM ACADEMIC_WARNING
                    WHERE student_id = @student_id
                    ORDER BY created_at DESC";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@student_id", StudentID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvWarnings.DataSource = dt;
                gvWarnings.DataBind();
            }
        }

        private void CreateAcademicWarning(
            decimal cgpa,
            decimal attendance,
            string riskLevel)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand checkCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ACADEMIC_WARNING
                    WHERE student_id = @student_id
                    AND warning_type = 'Performance Risk'
                    AND status = 'Active'", con);

                checkCmd.Parameters.AddWithValue("@student_id", StudentID);

                int exists = Convert.ToInt32(checkCmd.ExecuteScalar());

                if (exists > 0)
                {
                    return;
                }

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
                        'Performance Risk',
                        @message,
                        @cgpa,
                        @attendance,
                        'Active',
                        GETDATE()
                    )", con);

                insertCmd.Parameters.AddWithValue("@student_id", StudentID);
                insertCmd.Parameters.AddWithValue("@message",
                    "Student is identified as " + riskLevel +
                    " based on CGPA, attendance and failed subjects.");

                insertCmd.Parameters.AddWithValue("@cgpa", cgpa);
                insertCmd.Parameters.AddWithValue("@attendance", attendance);

                insertCmd.ExecuteNonQuery();
            }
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
    }
}