using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.LECTURER
{
    public partial class GradeManagement : System.Web.UI.Page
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
                LoadStatistics();
                LoadGrades();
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

                if (result == null)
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

                ddlCourse.Items.Insert(0,
                    new ListItem("Select Course", ""));
            }
        }

        private void LoadStatistics()
        {
            if (string.IsNullOrEmpty(ddlCourse.SelectedValue))
                return;

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand cmd1 = new SqlCommand(@"
                SELECT COUNT(*)
                FROM ENROLMENT
                WHERE course_id=@course_id
                AND status='Approved'", con);

                cmd1.Parameters.AddWithValue("@course_id",
                    ddlCourse.SelectedValue);

                lblTotalStudents.Text =
                    cmd1.ExecuteScalar().ToString();

                SqlCommand cmd2 = new SqlCommand(@"
                SELECT ISNULL(AVG(total_marks),0)
                FROM COURSE_MARKS cm
                INNER JOIN ENROLMENT e
                    ON cm.enrolment_id=e.enrolment_id
                WHERE e.course_id=@course_id", con);

                cmd2.Parameters.AddWithValue("@course_id",
                    ddlCourse.SelectedValue);

                lblAverageMark.Text =
                    Convert.ToDecimal(cmd2.ExecuteScalar())
                    .ToString("0.00");

                SqlCommand cmd3 = new SqlCommand(@"
                SELECT ISNULL(
                    CAST(
                        SUM(CASE WHEN total_marks >= 50 THEN 1 ELSE 0 END)
                        *100.0 /
                        NULLIF(COUNT(*),0)
                    AS DECIMAL(5,2)),0)
                FROM COURSE_MARKS cm
                INNER JOIN ENROLMENT e
                    ON cm.enrolment_id=e.enrolment_id
                WHERE e.course_id=@course_id", con);

                cmd3.Parameters.AddWithValue("@course_id",
                    ddlCourse.SelectedValue);

                decimal passRate =
                    Convert.ToDecimal(cmd3.ExecuteScalar());

                lblPassRate.Text =
                    passRate.ToString("0.00") + "%";

                lblFailRate.Text =
                    (100 - passRate).ToString("0.00") + "%";
            }
        }

        private void LoadGrades()
        {
            if (string.IsNullOrEmpty(ddlCourse.SelectedValue))
            {
                gvGrades.DataSource = null;
                gvGrades.DataBind();
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT
                    e.enrolment_id,
                    s.matric_number,
                    s.full_name,
                    p.programme_name,

                    ISNULL(cm.coursework_marks,0)
                        AS coursework_marks,

                    ISNULL(cm.final_exam_marks,0)
                        AS final_exam_marks,

                    ISNULL(cm.total_marks,0)
                        AS total_marks,

                    ISNULL(cm.grade,'')
                        AS grade,

                    ISNULL(cm.grade_point,0)
                        AS grade_point

                FROM ENROLMENT e

                INNER JOIN STUDENT s
                    ON e.student_id=s.student_id

                INNER JOIN PROGRAMME p
                    ON s.programme_id=p.programme_id

                LEFT JOIN COURSE_MARKS cm
                    ON e.enrolment_id=cm.enrolment_id

                WHERE e.course_id=@course_id
                AND e.status='Approved'";

                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    q += @"
                    AND
                    (
                        s.full_name LIKE '%' + @search + '%'
                        OR
                        s.matric_number LIKE '%' + @search + '%'
                    )";
                }

                q += " ORDER BY s.full_name";

                SqlDataAdapter da = new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue(
                    "@course_id",
                    ddlCourse.SelectedValue);

                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    da.SelectCommand.Parameters.AddWithValue(
                        "@search",
                        txtSearch.Text.Trim());
                }

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvGrades.DataSource = dt;
                gvGrades.DataBind();
            }
        }

        protected void ddlCourse_SelectedIndexChanged(
            object sender,
            EventArgs e)
        {
            LoadStatistics();
            LoadGrades();
        }

        protected void btnSearch_Click(
            object sender,
            EventArgs e)
        {
            LoadGrades();
        }

        protected void btnReset_Click(
            object sender,
            EventArgs e)
        {
            txtSearch.Text = "";
            LoadGrades();
        }

        protected void btnCalculateAll_Click(
            object sender,
            EventArgs e)
        {
            foreach (GridViewRow row in gvGrades.Rows)
            {
                TextBox txtCW =
                    (TextBox)row.FindControl("txtCoursework");

                TextBox txtFinal =
                    (TextBox)row.FindControl("txtFinal");

                decimal coursework = 0;
                decimal finalExam = 0;

                decimal.TryParse(
                    txtCW.Text,
                    out coursework);

                decimal.TryParse(
                    txtFinal.Text,
                    out finalExam);

                decimal total =
                    coursework + finalExam;

                string grade =
                    GetGrade(total);

                decimal point =
                    GetGradePoint(grade);
            }

            lblMessage.Text =
                "Grades calculated successfully.";

            lblMessage.CssClass =
                "text-success fw-bold";
        }

        protected void btnSaveAll_Click(
            object sender,
            EventArgs e)
        {
            using (SqlConnection con =
                new SqlConnection(cs))
            {
                con.Open();

                foreach (GridViewRow row in gvGrades.Rows)
                {
                    int enrolmentID =
                        Convert.ToInt32(
                        gvGrades.DataKeys[row.RowIndex].Value);

                    TextBox txtCW =
                        (TextBox)row.FindControl("txtCoursework");

                    TextBox txtFinal =
                        (TextBox)row.FindControl("txtFinal");

                    decimal coursework = 0;
                    decimal finalExam = 0;

                    decimal.TryParse(
                        txtCW.Text,
                        out coursework);

                    decimal.TryParse(
                        txtFinal.Text,
                        out finalExam);

                    decimal total =
                        coursework + finalExam;

                    string grade =
                        GetGrade(total);

                    decimal gradePoint =
                        GetGradePoint(grade);

                    SqlCommand checkCmd =
                        new SqlCommand(@"
                        SELECT COUNT(*)
                        FROM COURSE_MARKS
                        WHERE enrolment_id=@enrolment_id",
                        con);

                    checkCmd.Parameters.AddWithValue(
                        "@enrolment_id",
                        enrolmentID);

                    int count =
                        Convert.ToInt32(
                        checkCmd.ExecuteScalar());

                    if (count == 0)
                    {
                        SqlCommand insertCmd =
                            new SqlCommand(@"
                            INSERT INTO COURSE_MARKS
                            (
                                enrolment_id,
                                coursework_marks,
                                final_exam_marks,
                                total_marks,
                                grade,
                                grade_point
                            )
                            VALUES
                            (
                                @enrolment_id,
                                @coursework,
                                @final_exam,
                                @total,
                                @grade,
                                @grade_point
                            )", con);

                        insertCmd.Parameters.AddWithValue(
                            "@enrolment_id",
                            enrolmentID);

                        insertCmd.Parameters.AddWithValue(
                            "@coursework",
                            coursework);

                        insertCmd.Parameters.AddWithValue(
                            "@final_exam",
                            finalExam);

                        insertCmd.Parameters.AddWithValue(
                            "@total",
                            total);

                        insertCmd.Parameters.AddWithValue(
                            "@grade",
                            grade);

                        insertCmd.Parameters.AddWithValue(
                            "@grade_point",
                            gradePoint);

                        insertCmd.ExecuteNonQuery();
                    }
                    else
                    {
                        SqlCommand updateCmd =
                            new SqlCommand(@"
                            UPDATE COURSE_MARKS
                            SET
                                coursework_marks=@coursework,
                                final_exam_marks=@final_exam,
                                total_marks=@total,
                                grade=@grade,
                                grade_point=@grade_point
                            WHERE enrolment_id=@enrolment_id",
                            con);

                        updateCmd.Parameters.AddWithValue(
                            "@enrolment_id",
                            enrolmentID);

                        updateCmd.Parameters.AddWithValue(
                            "@coursework",
                            coursework);

                        updateCmd.Parameters.AddWithValue(
                            "@final_exam",
                            finalExam);

                        updateCmd.Parameters.AddWithValue(
                            "@total",
                            total);

                        updateCmd.Parameters.AddWithValue(
                            "@grade",
                            grade);

                        updateCmd.Parameters.AddWithValue(
                            "@grade_point",
                            gradePoint);

                        updateCmd.ExecuteNonQuery();
                    }
                }
            }

            lblMessage.Text =
                "Marks saved successfully.";

            lblMessage.CssClass =
                "text-success fw-bold";

            LoadStatistics();
            LoadGrades();
        }

        private string GetGrade(decimal marks)
        {
            if (marks >= 80) return "A";
            if (marks >= 75) return "A-";
            if (marks >= 70) return "B+";
            if (marks >= 65) return "B";
            if (marks >= 60) return "B-";
            if (marks >= 55) return "C+";
            if (marks >= 50) return "C";
            if (marks >= 45) return "D";
            return "F";
        }

        private decimal GetGradePoint(string grade)
        {
            switch (grade)
            {
                case "A": return 4.00m;
                case "A-": return 3.67m;
                case "B+": return 3.33m;
                case "B": return 3.00m;
                case "B-": return 2.67m;
                case "C+": return 2.33m;
                case "C": return 2.00m;
                case "D": return 1.00m;
                default: return 0.00m;
            }
        }

        protected void btnClearDraft_Click(
            object sender,
            EventArgs e)
        {
            LoadGrades();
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