using Student_Information_Management_System.HOP;
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web;

namespace Student_Information_Management_System.PresentationLayer.LECTURER
{
    public partial class Reports : System.Web.UI.Page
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
                LoadAcademicYears();
                LoadSemesters();
                LoadAllReports();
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
                    INNER JOIN COURSE c ON lc.course_id = c.course_id
                    WHERE lc.lecturer_id=@lecturer_id
                    ORDER BY course_display";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@lecturer_id", LecturerID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlCourse.DataSource = dt;
                ddlCourse.DataTextField = "course_display";
                ddlCourse.DataValueField = "course_id";
                ddlCourse.DataBind();

                ddlCourse.Items.Insert(0, new System.Web.UI.WebControls.ListItem("All Assigned Courses", "All"));
            }
        }

        private void LoadAcademicYears()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT DISTINCT academic_year
                    FROM LECTURER_COURSE
                    WHERE lecturer_id=@lecturer_id
                    AND academic_year IS NOT NULL
                    ORDER BY academic_year DESC";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@lecturer_id", LecturerID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlAcademicYear.DataSource = dt;
                ddlAcademicYear.DataTextField = "academic_year";
                ddlAcademicYear.DataValueField = "academic_year";
                ddlAcademicYear.DataBind();

                ddlAcademicYear.Items.Insert(0, new System.Web.UI.WebControls.ListItem("All Years", "All"));
            }
        }

        private void LoadSemesters()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT DISTINCT semester
                    FROM LECTURER_COURSE
                    WHERE lecturer_id=@lecturer_id
                    AND semester IS NOT NULL
                    ORDER BY semester";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@lecturer_id", LecturerID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlSemester.DataSource = dt;
                ddlSemester.DataTextField = "semester";
                ddlSemester.DataValueField = "semester";
                ddlSemester.DataBind();

                ddlSemester.Items.Insert(0, new System.Web.UI.WebControls.ListItem("All Semesters", "All"));
            }
        }

        protected void btnGenerate_Click(object sender, EventArgs e)
        {
            LoadAllReports();
        }

        private void LoadAllReports()
        {
            LoadSummaryCards();
            LoadAttendanceReport();
            LoadGradeReport();
            LoadRiskReport();
            LoadCoursePerformanceReport();
        }

        private void AddFilters(SqlCommand cmd)
        {
            cmd.Parameters.AddWithValue("@lecturer_id", LecturerID);

            if (ddlCourse.SelectedValue != "All")
                cmd.Parameters.AddWithValue("@course_id", Convert.ToInt32(ddlCourse.SelectedValue));

            if (ddlAcademicYear.SelectedValue != "All")
                cmd.Parameters.AddWithValue("@academic_year", ddlAcademicYear.SelectedValue);

            if (ddlSemester.SelectedValue != "All")
                cmd.Parameters.AddWithValue("@semester", ddlSemester.SelectedValue);
        }

        private string FilterSql(string alias)
        {
            string filter = "";

            if (ddlCourse.SelectedValue != "All")
                filter += " AND " + alias + ".course_id=@course_id";

            if (ddlAcademicYear.SelectedValue != "All")
                filter += " AND " + alias + ".academic_year=@academic_year";

            if (ddlSemester.SelectedValue != "All")
                filter += " AND " + alias + ".semester=@semester";

            return filter;
        }

        private void LoadSummaryCards()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand coursesCmd = new SqlCommand(@"
                    SELECT COUNT(DISTINCT lc.course_id)
                    FROM LECTURER_COURSE lc
                    WHERE lc.lecturer_id=@lecturer_id" + FilterSql("lc"), con);
                AddFilters(coursesCmd);
                lblCourses.Text = coursesCmd.ExecuteScalar().ToString();

                SqlCommand studentsCmd = new SqlCommand(@"
                    SELECT COUNT(DISTINCT e.student_id)
                    FROM ENROLMENT e
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id=lc.course_id
                        AND e.academic_year=lc.academic_year
                        AND e.semester=lc.semester
                    WHERE lc.lecturer_id=@lecturer_id" + FilterSql("lc"), con);
                AddFilters(studentsCmd);
                lblStudents.Text = studentsCmd.ExecuteScalar().ToString();

                SqlCommand riskCmd = new SqlCommand(@"
                    SELECT COUNT(DISTINCT s.student_id)
                    FROM ENROLMENT e
                    INNER JOIN STUDENT s ON e.student_id=s.student_id
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id=lc.course_id
                        AND e.academic_year=lc.academic_year
                        AND e.semester=lc.semester
                    LEFT JOIN COURSE_MARKS cm ON e.enrolment_id=cm.enrolment_id
                    WHERE lc.lecturer_id=@lecturer_id
                    AND (s.cgpa < 2.00 OR ISNULL(cm.total_marks, 100) < 50)" + FilterSql("lc"), con);
                AddFilters(riskCmd);
                lblRiskStudents.Text = riskCmd.ExecuteScalar().ToString();

                SqlCommand attendanceCmd = new SqlCommand(@"
                    SELECT
                        ISNULL(
                            CAST(
                                SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                                NULLIF(COUNT(a.attendance_id),0)
                            AS DECIMAL(5,2)),0)
                    FROM ATTENDANCE a
                    INNER JOIN ENROLMENT e ON a.enrolment_id=e.enrolment_id
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id=lc.course_id
                        AND e.academic_year=lc.academic_year
                        AND e.semester=lc.semester
                    WHERE lc.lecturer_id=@lecturer_id" + FilterSql("lc"), con);
                AddFilters(attendanceCmd);
                lblAvgAttendance.Text = attendanceCmd.ExecuteScalar().ToString() + "%";
            }
        }

        private void LoadAttendanceReport()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        s.matric_number AS [Matric No],
                        s.full_name AS [Student Name],
                        c.course_code AS [Course Code],
                        c.course_name AS [Course],
                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) AS [Present],
                        SUM(CASE WHEN a.status='Absent' THEN 1 ELSE 0 END) AS [Absent],
                        SUM(CASE WHEN a.status='Late' THEN 1 ELSE 0 END) AS [Late],
                        COUNT(a.attendance_id) AS [Total Classes],
                        CAST(
                            SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END) * 100.0 /
                            NULLIF(COUNT(a.attendance_id),0)
                        AS DECIMAL(5,2)) AS [Attendance %]
                    FROM ATTENDANCE a
                    INNER JOIN ENROLMENT e ON a.enrolment_id=e.enrolment_id
                    INNER JOIN STUDENT s ON e.student_id=s.student_id
                    INNER JOIN COURSE c ON e.course_id=c.course_id
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id=lc.course_id
                        AND e.academic_year=lc.academic_year
                        AND e.semester=lc.semester
                    WHERE lc.lecturer_id=@lecturer_id" + FilterSql("lc") + @"
                    GROUP BY s.matric_number, s.full_name, c.course_code, c.course_name
                    ORDER BY c.course_code, s.full_name";

                SqlCommand cmd = new SqlCommand(q, con);
                AddFilters(cmd);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvAttendanceReport.DataSource = dt;
                gvAttendanceReport.DataBind();
            }
        }

        private void LoadGradeReport()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        s.matric_number AS [Matric No],
                        s.full_name AS [Student Name],
                        c.course_code AS [Course Code],
                        c.course_name AS [Course],
                        ISNULL(cm.coursework_marks,0) AS [Coursework],
                        ISNULL(cm.final_exam_marks,0) AS [Final Exam],
                        ISNULL(cm.total_marks,0) AS [Total Marks],
                        ISNULL(cm.grade,'N/A') AS [Grade],
                        ISNULL(cm.grade_point,0) AS [Grade Point]
                    FROM ENROLMENT e
                    INNER JOIN STUDENT s ON e.student_id=s.student_id
                    INNER JOIN COURSE c ON e.course_id=c.course_id
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id=lc.course_id
                        AND e.academic_year=lc.academic_year
                        AND e.semester=lc.semester
                    LEFT JOIN COURSE_MARKS cm ON e.enrolment_id=cm.enrolment_id
                    WHERE lc.lecturer_id=@lecturer_id" + FilterSql("lc") + @"
                    ORDER BY c.course_code, s.full_name";

                SqlCommand cmd = new SqlCommand(q, con);
                AddFilters(cmd);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvGradeReport.DataSource = dt;
                gvGradeReport.DataBind();
            }
        }

        private void LoadRiskReport()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        s.matric_number AS [Matric No],
                        s.full_name AS [Student Name],
                        c.course_code AS [Course Code],
                        c.course_name AS [Course],
                        s.cgpa AS [CGPA],
                        ISNULL(cm.total_marks,0) AS [Total Marks],
                        CASE
                            WHEN s.cgpa < 2.00 THEN 'Academic Risk'
                            WHEN ISNULL(cm.total_marks,0) < 50 THEN 'Grade Risk'
                            ELSE 'Monitor'
                        END AS [Risk Type]
                    FROM ENROLMENT e
                    INNER JOIN STUDENT s ON e.student_id=s.student_id
                    INNER JOIN COURSE c ON e.course_id=c.course_id
                    INNER JOIN LECTURER_COURSE lc
                        ON e.course_id=lc.course_id
                        AND e.academic_year=lc.academic_year
                        AND e.semester=lc.semester
                    LEFT JOIN COURSE_MARKS cm ON e.enrolment_id=cm.enrolment_id
                    WHERE lc.lecturer_id=@lecturer_id
                    AND (s.cgpa < 2.00 OR ISNULL(cm.total_marks,100) < 50)" + FilterSql("lc") + @"
                    ORDER BY s.cgpa ASC, cm.total_marks ASC";

                SqlCommand cmd = new SqlCommand(q, con);
                AddFilters(cmd);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvRiskReport.DataSource = dt;
                gvRiskReport.DataBind();
            }
        }

        private void LoadCoursePerformanceReport()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        c.course_code AS [Course Code],
                        c.course_name AS [Course],
                        lc.academic_year AS [Academic Year],
                        lc.semester AS [Semester],
                        COUNT(DISTINCT e.student_id) AS [Students],
                        CAST(AVG(ISNULL(cm.total_marks,0)) AS DECIMAL(5,2)) AS [Average Marks],
                        SUM(CASE WHEN ISNULL(cm.total_marks,0) >= 50 THEN 1 ELSE 0 END) AS [Pass Count],
                        SUM(CASE WHEN ISNULL(cm.total_marks,0) < 50 THEN 1 ELSE 0 END) AS [Fail Count]
                    FROM LECTURER_COURSE lc
                    INNER JOIN COURSE c ON lc.course_id=c.course_id
                    LEFT JOIN ENROLMENT e
                        ON lc.course_id=e.course_id
                        AND lc.academic_year=e.academic_year
                        AND lc.semester=e.semester
                    LEFT JOIN COURSE_MARKS cm ON e.enrolment_id=cm.enrolment_id
                    WHERE lc.lecturer_id=@lecturer_id" + FilterSql("lc") + @"
                    GROUP BY c.course_code, c.course_name, lc.academic_year, lc.semester
                    ORDER BY lc.academic_year DESC, lc.semester, c.course_code";

                SqlCommand cmd = new SqlCommand(q, con);
                AddFilters(cmd);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvCoursePerformance.DataSource = dt;
                gvCoursePerformance.DataBind();
            }
        }

        protected void btnExportCsv_Click(object sender, EventArgs e)
        {
            DataTable dt = GetCoursePerformanceForExport();

            StringBuilder sb = new StringBuilder();

            foreach (DataColumn col in dt.Columns)
            {
                sb.Append(col.ColumnName + ",");
            }

            sb.AppendLine();

            foreach (DataRow row in dt.Rows)
            {
                foreach (DataColumn col in dt.Columns)
                {
                    string value = row[col].ToString().Replace(",", " ");
                    sb.Append(value + ",");
                }

                sb.AppendLine();
            }

            Response.Clear();
            Response.Buffer = true;
            Response.AddHeader("content-disposition", "attachment;filename=LecturerReport.csv");
            Response.Charset = "";
            Response.ContentType = "text/csv";
            Response.Output.Write(sb.ToString());
            Response.Flush();
            Response.End();
        }

        private DataTable GetCoursePerformanceForExport()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        c.course_code AS [Course Code],
                        c.course_name AS [Course],
                        lc.academic_year AS [Academic Year],
                        lc.semester AS [Semester],
                        COUNT(DISTINCT e.student_id) AS [Students],
                        CAST(AVG(ISNULL(cm.total_marks,0)) AS DECIMAL(5,2)) AS [Average Marks],
                        SUM(CASE WHEN ISNULL(cm.total_marks,0) >= 50 THEN 1 ELSE 0 END) AS [Pass Count],
                        SUM(CASE WHEN ISNULL(cm.total_marks,0) < 50 THEN 1 ELSE 0 END) AS [Fail Count]
                    FROM LECTURER_COURSE lc
                    INNER JOIN COURSE c ON lc.course_id=c.course_id
                    LEFT JOIN ENROLMENT e
                        ON lc.course_id=e.course_id
                        AND lc.academic_year=e.academic_year
                        AND lc.semester=e.semester
                    LEFT JOIN COURSE_MARKS cm ON e.enrolment_id=cm.enrolment_id
                    WHERE lc.lecturer_id=@lecturer_id" + FilterSql("lc") + @"
                    GROUP BY c.course_code, c.course_name, lc.academic_year, lc.semester";

                SqlCommand cmd = new SqlCommand(q, con);
                AddFilters(cmd);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                return dt;
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/PresentationLayer/LECTURER/LoginPage.aspx");
        }
    }
}
