using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.STUDENT
{
    public partial class AcademicTranscript : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

        private int StudentID
        {
            get { return Convert.ToInt32(Session["StudentID"]); }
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
                LoadStudentInfo();
                GenerateTranscript();
            }
        }

        private void LoadStudentInfo()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        s.full_name,
                        s.matric_number,
                        s.status,
                        ISNULL(s.cgpa, 0) AS cgpa,
                        p.programme_name,
                        p.department
                    FROM STUDENT s
                    INNER JOIN PROGRAMME p
                        ON s.programme_id = p.programme_id
                    WHERE s.student_id = @student_id";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();

                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    lblStudentName.Text = dr["full_name"].ToString();
                    lblMatric.Text = dr["matric_number"].ToString();
                    lblProgramme.Text = dr["programme_name"].ToString();
                    lblDepartment.Text = dr["department"].ToString();
                    lblStatus.Text = dr["status"].ToString();

                    decimal cgpa = Convert.ToDecimal(dr["cgpa"]);
                    lblCGPA.Text = cgpa.ToString("0.00");
                    lblFinalCGPA.Text = cgpa.ToString("0.00");

                    if (cgpa >= 3.50m)
                    {
                        lblStanding.Text = "Dean List";
                    }
                    else if (cgpa >= 2.00m)
                    {
                        lblStanding.Text = "Good Standing";
                    }
                    else if (cgpa > 0)
                    {
                        lblStanding.Text = "Academic Warning";
                    }
                    else
                    {
                        lblStanding.Text = "No Result";
                    }

                    lblGeneratedDate.Text = DateTime.Now.ToString("yyyy-MM-dd");
                }
                else
                {
                    lblMessage.Text = "Student profile not found.";
                    lblMessage.CssClass = "d-block text-danger text-center fw-bold mb-3 no-print";
                }
            }
        }

        private void GenerateTranscript()
        {
            DataTable dt = GetTranscriptData();

            if (dt.Rows.Count == 0)
            {
                phTranscript.Controls.Clear();
                lblMessage.Text = "No published academic results found for transcript generation.";
                lblMessage.CssClass = "d-block text-danger text-center fw-bold mb-3 no-print";
                return;
            }

            StringBuilder html = new StringBuilder();

            decimal cumulativeQualityPoints = 0;
            int cumulativeCredits = 0;
            int creditsEarned = 0;

            DataView view = new DataView(dt);
            DataTable semesters = view.ToTable(true, "academic_year", "semester");

            foreach (DataRow semRow in semesters.Rows)
            {
                string academicYear = semRow["academic_year"].ToString();
                string semester = semRow["semester"].ToString();

                DataRow[] rows = dt.Select(
                    "academic_year = '" + academicYear.Replace("'", "''") +
                    "' AND semester = '" + semester.Replace("'", "''") + "'");

                decimal semesterQualityPoints = 0;
                int semesterCredits = 0;

                html.Append("<div class='semester-title'>");
                html.Append(academicYear + " - " + semester);
                html.Append("</div>");

                html.Append("<table class='table table-bordered table-sm'>");
                html.Append("<thead>");
                html.Append("<tr>");
                html.Append("<th>Course Code</th>");
                html.Append("<th>Course Name</th>");
                html.Append("<th>Credit Hours</th>");
                html.Append("<th>Grade</th>");
                html.Append("<th>Grade Point</th>");
                html.Append("<th>CH × GP</th>");
                html.Append("</tr>");
                html.Append("</thead>");
                html.Append("<tbody>");

                foreach (DataRow row in rows)
                {
                    int creditHours = Convert.ToInt32(row["credit_hours"]);
                    decimal gradePoint = Convert.ToDecimal(row["grade_point"]);
                    decimal qualityPoint = creditHours * gradePoint;
                    string grade = row["grade"].ToString();

                    semesterCredits += creditHours;
                    semesterQualityPoints += qualityPoint;

                    cumulativeCredits += creditHours;
                    cumulativeQualityPoints += qualityPoint;

                    if (grade != "F")
                    {
                        creditsEarned += creditHours;
                    }

                    html.Append("<tr>");
                    html.Append("<td>" + row["course_code"] + "</td>");
                    html.Append("<td>" + row["course_name"] + "</td>");
                    html.Append("<td>" + creditHours + "</td>");
                    html.Append("<td>" + grade + "</td>");
                    html.Append("<td>" + gradePoint.ToString("0.00") + "</td>");
                    html.Append("<td>" + qualityPoint.ToString("0.00") + "</td>");
                    html.Append("</tr>");
                }

                decimal semesterGPA = 0;

                if (semesterCredits > 0)
                {
                    semesterGPA = semesterQualityPoints / semesterCredits;
                }

                html.Append("</tbody>");
                html.Append("</table>");

                html.Append("<div class='fw-bold mb-3'>");
                html.Append("Semester Quality Points: " + semesterQualityPoints.ToString("0.00"));
                html.Append(" | Semester Credit Hours: " + semesterCredits);
                html.Append(" | Semester GPA: " + semesterGPA.ToString("0.00"));
                html.Append("</div>");
            }

            decimal finalCGPA = 0;

            if (cumulativeCredits > 0)
            {
                finalCGPA = cumulativeQualityPoints / cumulativeCredits;
            }

            lblCreditsEarned.Text = creditsEarned.ToString();
            lblFinalCGPA.Text = finalCGPA.ToString("0.00");
            lblCGPA.Text = finalCGPA.ToString("0.00");

            UpdateStudentCGPA(finalCGPA);

            phTranscript.Controls.Clear();
            phTranscript.Controls.Add(new Literal
            {
                Text = html.ToString()
            });
        }

        private DataTable GetTranscriptData()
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
                        ISNULL(cm.grade, 'N/A') AS grade,
                        ISNULL(cm.grade_point, 0) AS grade_point
                    FROM COURSE_MARKS cm
                    INNER JOIN ENROLMENT e
                        ON cm.enrolment_id = e.enrolment_id
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    WHERE e.student_id = @student_id
                    AND e.status = 'Approved'
                    AND cm.grade IS NOT NULL
                    AND cm.grade <> 'N/A'
                    ORDER BY
                        e.academic_year,
                        e.semester,
                        c.course_code";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@student_id", StudentID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                return dt;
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

        protected void btnRefresh_Click(object sender, EventArgs e)
        {
            LoadStudentInfo();
            GenerateTranscript();

            lblMessage.Text = "Transcript refreshed successfully.";
            lblMessage.CssClass = "d-block text-success text-center fw-bold mb-3 no-print";
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("LoginPage.aspx");
        }
    }
}