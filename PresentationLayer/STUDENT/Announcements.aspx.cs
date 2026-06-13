using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace Student_Information_Management_System.STUDENT
{
    public partial class Announcements : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

        private int StudentID
        {
            get
            {
                return Convert.ToInt32(Session["StudentID"]);
            }
        }

        private int UserID
        {
            get
            {
                return Convert.ToInt32(Session["UserID"]);
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null ||
                Session["Role"].ToString() != "STUDENT")
            {
                Response.Redirect("../../LoginPage.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadCourses();
                LoadAnnouncementStatistics();
                LoadAnnouncements();
            }
        }

        private void LoadCourses()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT DISTINCT
                    c.course_id,
                    c.course_name
                FROM ENROLMENT e
                INNER JOIN COURSE c
                    ON e.course_id = c.course_id
                WHERE e.student_id = @student_id
                ORDER BY c.course_name";

                SqlDataAdapter da =
                    new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue(
                    "@student_id",
                    StudentID);

                DataTable dt =
                    new DataTable();

                da.Fill(dt);

                ddlCourse.DataSource = dt;
                ddlCourse.DataTextField = "course_name";
                ddlCourse.DataValueField = "course_id";
                ddlCourse.DataBind();

                ddlCourse.Items.Insert(
                    0,
                    new System.Web.UI.WebControls.ListItem(
                        "All Courses",
                        ""));
            }
        }

        private void LoadAnnouncementStatistics()
        {
            using (SqlConnection con =
                new SqlConnection(cs))
            {
                con.Open();

                SqlCommand totalCmd =
                    new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ANNOUNCEMENT",
                    con);

                lblTotalAnnouncements.Text =
                    totalCmd.ExecuteScalar().ToString();

                SqlCommand courseCmd =
                    new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ANNOUNCEMENT
                    WHERE course_id IS NOT NULL",
                    con);

                lblCourseAnnouncements.Text =
                    courseCmd.ExecuteScalar().ToString();

                SqlCommand generalCmd =
                    new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ANNOUNCEMENT
                    WHERE course_id IS NULL",
                    con);

                lblGeneralAnnouncements.Text =
                    generalCmd.ExecuteScalar().ToString();
            }
        }

        private void LoadAnnouncements()
        {
            using (SqlConnection con =
                new SqlConnection(cs))
            {
                string q = @"
                SELECT
                    a.announcement_id,
                    a.title,
                    a.content,
                    a.posted_at,

                    u.username AS posted_by_name,

                    ISNULL(
                        c.course_name,
                        'General'
                    ) AS course_name

                FROM ANNOUNCEMENT a

                INNER JOIN [USER] u
                    ON a.posted_by = u.user_id

                LEFT JOIN COURSE c
                    ON a.course_id = c.course_id

                WHERE 1=1 ";

                if (!string.IsNullOrWhiteSpace(
                    txtSearch.Text))
                {
                    q += @"
                    AND
                    (
                        a.title LIKE '%' + @search + '%'
                        OR
                        a.content LIKE '%' + @search + '%'
                    )";
                }

                if (!string.IsNullOrWhiteSpace(
                    ddlCourse.SelectedValue))
                {
                    q += @"
                    AND a.course_id=@course_id";
                }

                if (ddlType.SelectedValue == "General")
                {
                    q += @"
                    AND a.course_id IS NULL";
                }

                if (ddlType.SelectedValue == "Course")
                {
                    q += @"
                    AND a.course_id IS NOT NULL";
                }

                q += @"
                ORDER BY
                    a.posted_at DESC";

                SqlDataAdapter da =
                    new SqlDataAdapter(q, con);

                if (!string.IsNullOrWhiteSpace(
                    txtSearch.Text))
                {
                    da.SelectCommand.Parameters.AddWithValue(
                        "@search",
                        txtSearch.Text.Trim());
                }

                if (!string.IsNullOrWhiteSpace(
                    ddlCourse.SelectedValue))
                {
                    da.SelectCommand.Parameters.AddWithValue(
                        "@course_id",
                        ddlCourse.SelectedValue);
                }

                DataTable dt =
                    new DataTable();

                da.Fill(dt);

                rptAnnouncements.DataSource = dt;
                rptAnnouncements.DataBind();

                if (dt.Rows.Count == 0)
                {
                    lblMessage.Text =
                        "No announcements found.";

                    lblMessage.CssClass =
                        "text-muted fw-bold";
                }
                else
                {
                    lblMessage.Text = "";
                }
            }
        }

        protected void btnSearch_Click(
            object sender,
            EventArgs e)
        {
            LoadAnnouncements();
        }

        protected void btnReset_Click(
            object sender,
            EventArgs e)
        {
            txtSearch.Text = "";

            ddlType.SelectedIndex = 0;

            ddlCourse.SelectedIndex = 0;

            LoadAnnouncements();
        }

        protected void btnLogout_Click(
            object sender,
            EventArgs e)
        {
            Session.Clear();

            Session.Abandon();

            Response.Redirect(
                "../../LoginPage.aspx");
        }
    }
}