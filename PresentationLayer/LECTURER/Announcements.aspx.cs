using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.LECTURER
{
    public partial class Announcements : System.Web.UI.Page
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
                Response.Redirect("~/PresentationLayer/LECTURER/LoginPage.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            EnsureAnnouncementColumns();

            if (!IsPostBack)
            {
                LoadCourses();
                LoadStatistics();
                LoadAnnouncements();

                btnUpdate.Enabled = false;
            }
        }

        private void EnsureAnnouncementColumns()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    IF COL_LENGTH('ANNOUNCEMENT','priority') IS NULL
                    BEGIN
                        ALTER TABLE ANNOUNCEMENT
                        ADD priority VARCHAR(20) DEFAULT 'Normal'
                    END

                    IF COL_LENGTH('ANNOUNCEMENT','is_active') IS NULL
                    BEGIN
                        ALTER TABLE ANNOUNCEMENT
                        ADD is_active BIT DEFAULT 1
                    END

                    IF COL_LENGTH('ANNOUNCEMENT','is_edited') IS NULL
                    BEGIN
                        ALTER TABLE ANNOUNCEMENT
                        ADD is_edited BIT DEFAULT 0
                    END

                    IF COL_LENGTH('ANNOUNCEMENT','updated_at') IS NULL
                    BEGIN
                        ALTER TABLE ANNOUNCEMENT
                        ADD updated_at DATETIME NULL
                    END
                ", con);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private int GetLecturerID()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT lecturer_id
                    FROM LECTURER
                    WHERE user_id = @user_id", con);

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

        private void LoadCourses()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT DISTINCT
                        c.course_id,
                        c.course_code + ' - ' + c.course_name AS course_name
                    FROM LECTURER_COURSE lc
                    INNER JOIN LECTURER l
                        ON lc.lecturer_id = l.lecturer_id
                    INNER JOIN COURSE c
                        ON lc.course_id = c.course_id
                    WHERE l.user_id = @user_id
                    AND c.is_active = 1
                    ORDER BY course_name";

                SqlDataAdapter da = new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue("@user_id", UserID);

                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlCourse.DataSource = dt;
                ddlCourse.DataTextField = "course_name";
                ddlCourse.DataValueField = "course_id";
                ddlCourse.DataBind();
                ddlCourse.Items.Insert(0, new ListItem("-- Select Course --", ""));

                ddlFilterCourse.DataSource = dt.Copy();
                ddlFilterCourse.DataTextField = "course_name";
                ddlFilterCourse.DataValueField = "course_id";
                ddlFilterCourse.DataBind();
                ddlFilterCourse.Items.Insert(0, new ListItem("All Courses", ""));
            }
        }

        private void LoadStatistics()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand cmd1 = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ANNOUNCEMENT
                    WHERE posted_by = @user_id", con);

                cmd1.Parameters.AddWithValue("@user_id", UserID);

                lblTotalAnnouncements.Text =
                    cmd1.ExecuteScalar().ToString();

                SqlCommand cmd2 = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM LECTURER_COURSE lc
                    INNER JOIN LECTURER l
                        ON lc.lecturer_id = l.lecturer_id
                    WHERE l.user_id = @user_id", con);

                cmd2.Parameters.AddWithValue("@user_id", UserID);

                lblAssignedCourses.Text =
                    cmd2.ExecuteScalar().ToString();

                SqlCommand cmd3 = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM ANNOUNCEMENT
                    WHERE posted_by = @user_id
                    AND ISNULL(is_active, 1) = 1", con);

                cmd3.Parameters.AddWithValue("@user_id", UserID);

                lblActiveAnnouncements.Text =
                    cmd3.ExecuteScalar().ToString();
            }
        }

        private void LoadAnnouncements()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        a.announcement_id,
                        a.title,
                        a.content,
                        ISNULL(a.priority, 'Normal') AS priority,
                        ISNULL(a.is_active, 1) AS is_active,
                        ISNULL(a.is_edited, 0) AS is_edited,
                        ISNULL(a.updated_at, a.posted_at) AS updated_at,
                        a.posted_at,
                        ISNULL(c.course_name, 'General') AS course_name
                    FROM ANNOUNCEMENT a
                    LEFT JOIN COURSE c
                        ON a.course_id = c.course_id
                    WHERE a.posted_by = @user_id";

                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    q += @"
                    AND
                    (
                        a.title LIKE '%' + @search + '%'
                        OR a.content LIKE '%' + @search + '%'
                        OR c.course_name LIKE '%' + @search + '%'
                    )";
                }

                if (!string.IsNullOrWhiteSpace(ddlFilterCourse.SelectedValue))
                {
                    q += @"
                    AND a.course_id = @course_id";
                }

                q += @"
                    ORDER BY a.posted_at DESC, a.announcement_id DESC";

                SqlDataAdapter da = new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue("@user_id", UserID);

                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    da.SelectCommand.Parameters.AddWithValue(
                        "@search",
                        txtSearch.Text.Trim()
                    );
                }

                if (!string.IsNullOrWhiteSpace(ddlFilterCourse.SelectedValue))
                {
                    da.SelectCommand.Parameters.AddWithValue(
                        "@course_id",
                        ddlFilterCourse.SelectedValue
                    );
                }

                DataTable dt = new DataTable();
                da.Fill(dt);

                rptAnnouncements.DataSource = dt;
                rptAnnouncements.DataBind();
            }
        }

        protected void btnPost_Click(object sender, EventArgs e)
        {
            if (!ValidateAnnouncementForm())
            {
                return;
            }

            int courseId = Convert.ToInt32(ddlCourse.SelectedValue);

            if (!IsCourseAssignedToLecturer(courseId))
            {
                ShowError("You can only post announcements for courses assigned to you.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    SqlCommand cmd = new SqlCommand(@"
                        INSERT INTO ANNOUNCEMENT
                        (
                            posted_by,
                            course_id,
                            target_role,
                            title,
                            content,
                            priority,
                            is_active,
                            is_edited,
                            posted_at,
                            updated_at
                        )
                        VALUES
                        (
                            @posted_by,
                            @course_id,
                            @target_role,
                            @title,
                            @content,
                            @priority,
                            1,
                            0,
                            GETDATE(),
                            NULL
                        );

                        SELECT SCOPE_IDENTITY();", con, tx);

                    cmd.Parameters.AddWithValue("@posted_by", UserID);
                    cmd.Parameters.AddWithValue("@course_id", courseId);
                    cmd.Parameters.AddWithValue("@target_role", ddlTargetRole.SelectedValue);
                    cmd.Parameters.AddWithValue("@title", txtTitle.Text.Trim());
                    cmd.Parameters.AddWithValue("@content", txtContent.Text.Trim());
                    cmd.Parameters.AddWithValue("@priority", ddlPriority.SelectedValue);

                    int announcementId = Convert.ToInt32(cmd.ExecuteScalar());

                    CreateNotifications(con, tx, courseId, txtTitle.Text.Trim());

                    InsertTransactionLog(
                        con,
                        tx,
                        "POST_ANNOUNCEMENT",
                        announcementId,
                        "Lecturer posted announcement: " + txtTitle.Text.Trim()
                    );

                    tx.Commit();

                    ClearForm();
                    LoadAnnouncements();
                    LoadStatistics();

                    ShowSuccess("Announcement posted successfully.");
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError("Failed to post announcement: " + ex.Message);
                }
            }
        }

        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(hfAnnouncementID.Value))
            {
                ShowError("Please click Edit on an announcement before updating.");
                return;
            }

            if (!ValidateAnnouncementForm())
            {
                return;
            }

            int announcementId = Convert.ToInt32(hfAnnouncementID.Value);
            int courseId = Convert.ToInt32(ddlCourse.SelectedValue);

            if (!IsCourseAssignedToLecturer(courseId))
            {
                ShowError("You can only update announcements for courses assigned to you.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    SqlCommand cmd = new SqlCommand(@"
                        UPDATE ANNOUNCEMENT
                        SET
                            course_id = @course_id,
                            target_role = @target_role,
                            title = @title,
                            content = @content,
                            priority = @priority,
                            is_edited = 1,
                            updated_at = GETDATE()
                        WHERE announcement_id = @announcement_id
                        AND posted_by = @posted_by", con, tx);

                    cmd.Parameters.AddWithValue("@course_id", courseId);
                    cmd.Parameters.AddWithValue("@target_role", ddlTargetRole.SelectedValue);
                    cmd.Parameters.AddWithValue("@title", txtTitle.Text.Trim());
                    cmd.Parameters.AddWithValue("@content", txtContent.Text.Trim());
                    cmd.Parameters.AddWithValue("@priority", ddlPriority.SelectedValue);
                    cmd.Parameters.AddWithValue("@announcement_id", announcementId);
                    cmd.Parameters.AddWithValue("@posted_by", UserID);

                    int rows = cmd.ExecuteNonQuery();

                    if (rows == 0)
                    {
                        tx.Rollback();
                        ShowError("Announcement not found or you are not allowed to update it.");
                        return;
                    }

                    InsertTransactionLog(
                        con,
                        tx,
                        "UPDATE_ANNOUNCEMENT",
                        announcementId,
                        "Lecturer updated announcement: " + txtTitle.Text.Trim()
                    );

                    tx.Commit();

                    ClearForm();
                    LoadAnnouncements();
                    LoadStatistics();

                    ShowSuccess("Announcement updated successfully.");
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError("Failed to update announcement: " + ex.Message);
                }
            }
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ClearForm();
            ShowSuccess("Form cleared.");
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadAnnouncements();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";

            if (ddlFilterCourse.Items.Count > 0)
            {
                ddlFilterCourse.SelectedIndex = 0;
            }

            LoadAnnouncements();
            ShowSuccess("Filters reset successfully.");
        }

        protected void rptAnnouncements_ItemCommand(
            object source,
            RepeaterCommandEventArgs e)
        {
            int announcementId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "EditAnnouncement")
            {
                LoadAnnouncementForEdit(announcementId);
            }
            else if (e.CommandName == "Deactivate")
            {
                UpdateAnnouncementStatus(announcementId, false);
            }
            else if (e.CommandName == "Activate")
            {
                UpdateAnnouncementStatus(announcementId, true);
            }
            else if (e.CommandName == "DeleteAnnouncement")
            {
                DeleteAnnouncement(announcementId);
            }
        }

        private void LoadAnnouncementForEdit(int announcementId)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT
                        announcement_id,
                        course_id,
                        target_role,
                        title,
                        content,
                        ISNULL(priority, 'Normal') AS priority
                    FROM ANNOUNCEMENT
                    WHERE announcement_id = @announcement_id
                    AND posted_by = @posted_by", con);

                cmd.Parameters.AddWithValue("@announcement_id", announcementId);
                cmd.Parameters.AddWithValue("@posted_by", UserID);

                con.Open();

                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    hfAnnouncementID.Value = dr["announcement_id"].ToString();

                    string courseId = dr["course_id"].ToString();
                    string targetRole = dr["target_role"].ToString();
                    string priority = dr["priority"].ToString();

                    if (ddlCourse.Items.FindByValue(courseId) != null)
                    {
                        ddlCourse.SelectedValue = courseId;
                    }

                    if (ddlTargetRole.Items.FindByValue(targetRole) != null)
                    {
                        ddlTargetRole.SelectedValue = targetRole;
                    }

                    if (ddlPriority.Items.FindByValue(priority) != null)
                    {
                        ddlPriority.SelectedValue = priority;
                    }

                    txtTitle.Text = dr["title"].ToString();
                    txtContent.Text = dr["content"].ToString();

                    btnPost.Enabled = false;
                    btnUpdate.Enabled = true;

                    ShowSuccess("Announcement loaded for editing. Make your changes and click Update Announcement.");
                }
                else
                {
                    ShowError("Announcement not found.");
                }
            }
        }

        private void UpdateAnnouncementStatus(int announcementId, bool isActive)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    SqlCommand cmd = new SqlCommand(@"
                        UPDATE ANNOUNCEMENT
                        SET
                            is_active = @is_active,
                            is_edited = 1,
                            updated_at = GETDATE()
                        WHERE announcement_id = @announcement_id
                        AND posted_by = @posted_by", con, tx);

                    cmd.Parameters.AddWithValue("@is_active", isActive);
                    cmd.Parameters.AddWithValue("@announcement_id", announcementId);
                    cmd.Parameters.AddWithValue("@posted_by", UserID);

                    int rows = cmd.ExecuteNonQuery();

                    if (rows == 0)
                    {
                        tx.Rollback();
                        ShowError("Announcement not found or you are not allowed to update it.");
                        return;
                    }

                    InsertTransactionLog(
                        con,
                        tx,
                        isActive ? "ACTIVATE_ANNOUNCEMENT" : "DEACTIVATE_ANNOUNCEMENT",
                        announcementId,
                        isActive ? "Lecturer activated announcement." : "Lecturer deactivated announcement."
                    );

                    tx.Commit();

                    LoadAnnouncements();
                    LoadStatistics();

                    if (isActive)
                    {
                        ShowSuccess("Announcement activated successfully.");
                    }
                    else
                    {
                        ShowSuccess("Announcement deactivated successfully.");
                    }
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError("Failed to update announcement status: " + ex.Message);
                }
            }
        }

        private void DeleteAnnouncement(int announcementId)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    SqlCommand deleteReads = new SqlCommand(@"
                        IF OBJECT_ID('ANNOUNCEMENT_READ','U') IS NOT NULL
                        BEGIN
                            DELETE FROM ANNOUNCEMENT_READ
                            WHERE announcement_id = @announcement_id
                        END", con, tx);

                    deleteReads.Parameters.AddWithValue("@announcement_id", announcementId);
                    deleteReads.ExecuteNonQuery();

                    SqlCommand deleteAnnouncement = new SqlCommand(@"
                        DELETE FROM ANNOUNCEMENT
                        WHERE announcement_id = @announcement_id
                        AND posted_by = @posted_by", con, tx);

                    deleteAnnouncement.Parameters.AddWithValue("@announcement_id", announcementId);
                    deleteAnnouncement.Parameters.AddWithValue("@posted_by", UserID);

                    int rows = deleteAnnouncement.ExecuteNonQuery();

                    if (rows == 0)
                    {
                        tx.Rollback();
                        ShowError("Announcement not found or you are not allowed to delete it.");
                        return;
                    }

                    InsertTransactionLog(
                        con,
                        tx,
                        "DELETE_ANNOUNCEMENT",
                        announcementId,
                        "Lecturer deleted announcement."
                    );

                    tx.Commit();

                    ClearForm();
                    LoadAnnouncements();
                    LoadStatistics();

                    ShowSuccess("Announcement deleted successfully.");
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError("Failed to delete announcement: " + ex.Message);
                }
            }
        }

        private void CreateNotifications(
            SqlConnection con,
            SqlTransaction tx,
            int courseId,
            string title)
        {
            if (ddlTargetRole.SelectedValue == "ALL")
            {
                SqlCommand notifyAll = new SqlCommand(@"
                    INSERT INTO NOTIFICATION
                    (
                        user_id,
                        type,
                        message,
                        is_read,
                        created_at
                    )
                    SELECT
                        user_id,
                        'Announcement',
                        @message,
                        0,
                        GETDATE()
                    FROM [USER]
                    WHERE role = 'STUDENT'
                    AND is_active = 1", con, tx);

                notifyAll.Parameters.AddWithValue(
                    "@message",
                    "New Announcement: " + title
                );

                notifyAll.ExecuteNonQuery();
            }
            else
            {
                SqlCommand notifyCourseStudents = new SqlCommand(@"
                    INSERT INTO NOTIFICATION
                    (
                        user_id,
                        type,
                        message,
                        is_read,
                        created_at
                    )
                    SELECT DISTINCT
                        s.user_id,
                        'Announcement',
                        @message,
                        0,
                        GETDATE()
                    FROM ENROLMENT e
                    INNER JOIN STUDENT s
                        ON e.student_id = s.student_id
                    WHERE e.course_id = @course_id
                    AND e.status = 'Approved'", con, tx);

                notifyCourseStudents.Parameters.AddWithValue("@course_id", courseId);
                notifyCourseStudents.Parameters.AddWithValue(
                    "@message",
                    "New Course Announcement: " + title
                );

                notifyCourseStudents.ExecuteNonQuery();
            }
        }

        private void InsertTransactionLog(
            SqlConnection con,
            SqlTransaction tx,
            string actionType,
            int recordId,
            string description)
        {
            SqlCommand log = new SqlCommand(@"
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
                    @action_type,
                    'ANNOUNCEMENT',
                    @record_id,
                    @description,
                    GETDATE()
                )", con, tx);

            log.Parameters.AddWithValue("@user_id", UserID);
            log.Parameters.AddWithValue("@action_type", actionType);
            log.Parameters.AddWithValue("@record_id", recordId);
            log.Parameters.AddWithValue("@description", description);

            log.ExecuteNonQuery();
        }

        private bool ValidateAnnouncementForm()
        {
            if (string.IsNullOrWhiteSpace(ddlCourse.SelectedValue))
            {
                ShowError("Please select a course.");
                return false;
            }

            if (string.IsNullOrWhiteSpace(txtTitle.Text))
            {
                ShowError("Announcement title is required.");
                return false;
            }

            if (txtTitle.Text.Trim().Length > 200)
            {
                ShowError("Announcement title cannot exceed 200 characters.");
                return false;
            }

            if (string.IsNullOrWhiteSpace(txtContent.Text))
            {
                ShowError("Announcement content is required.");
                return false;
            }

            if (string.IsNullOrWhiteSpace(ddlPriority.SelectedValue))
            {
                ShowError("Please select announcement priority.");
                return false;
            }

            if (string.IsNullOrWhiteSpace(ddlTargetRole.SelectedValue))
            {
                ShowError("Please select target role.");
                return false;
            }

            return true;
        }

        private bool IsCourseAssignedToLecturer(int courseId)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM LECTURER_COURSE lc
                    INNER JOIN LECTURER l
                        ON lc.lecturer_id = l.lecturer_id
                    WHERE l.user_id = @user_id
                    AND lc.course_id = @course_id", con);

                cmd.Parameters.AddWithValue("@user_id", UserID);
                cmd.Parameters.AddWithValue("@course_id", courseId);

                con.Open();

                int count = Convert.ToInt32(cmd.ExecuteScalar());

                return count > 0;
            }
        }

        private void ClearForm()
        {
            hfAnnouncementID.Value = "";

            if (ddlCourse.Items.Count > 0)
            {
                ddlCourse.SelectedIndex = 0;
            }

            if (ddlPriority.Items.FindByValue("Normal") != null)
            {
                ddlPriority.SelectedValue = "Normal";
            }

            if (ddlTargetRole.Items.FindByValue("STUDENT") != null)
            {
                ddlTargetRole.SelectedValue = "STUDENT";
            }

            txtTitle.Text = "";
            txtContent.Text = "";

            btnPost.Enabled = true;
            btnUpdate.Enabled = false;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("~/PresentationLayer/LECTURER/LoginPage.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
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