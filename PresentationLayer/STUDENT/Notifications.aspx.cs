using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.STUDENT
{
    public partial class Notifications : System.Web.UI.Page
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
                LoadNotifications();
                LoadNotificationStats();
            }
        }

        private void LoadNotifications()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        notification_id,
                        type,
                        message,
                        is_read,
                        created_at
                    FROM NOTIFICATION
                    WHERE user_id = @user_id
                    AND (@type = '' OR type LIKE '%' + @type + '%')
                    ORDER BY is_read ASC, created_at DESC";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue("@user_id", UserID);
                da.SelectCommand.Parameters.AddWithValue("@type", ddlType.SelectedValue);

                DataTable dt = new DataTable();
                da.Fill(dt);

                rptNotifications.DataSource = dt;
                rptNotifications.DataBind();

                if (dt.Rows.Count == 0)
                {
                    ShowInfo("No notifications found.");
                }
                else
                {
                    lblMessage.Text = "";
                }
            }
        }

        private void LoadNotificationStats()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand totalCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM NOTIFICATION
                    WHERE user_id = @user_id", con);

                totalCmd.Parameters.AddWithValue("@user_id", UserID);
                lblTotalNotifications.Text = totalCmd.ExecuteScalar().ToString();

                SqlCommand unreadCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM NOTIFICATION
                    WHERE user_id = @user_id
                    AND is_read = 0", con);

                unreadCmd.Parameters.AddWithValue("@user_id", UserID);
                lblUnreadNotifications.Text = unreadCmd.ExecuteScalar().ToString();

                SqlCommand readCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM NOTIFICATION
                    WHERE user_id = @user_id
                    AND is_read = 1", con);

                readCmd.Parameters.AddWithValue("@user_id", UserID);
                lblReadNotifications.Text = readCmd.ExecuteScalar().ToString();
            }
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            LoadNotifications();
            LoadNotificationStats();
        }

        protected void btnMarkAll_Click(object sender, EventArgs e)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    UPDATE NOTIFICATION
                    SET is_read = 1
                    WHERE user_id = @user_id";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();
                cmd.ExecuteNonQuery();
            }

            LoadNotifications();
            LoadNotificationStats();

            ShowSuccess("All notifications marked as read.");
        }

        protected void btnDeleteRead_Click(object sender, EventArgs e)
        {
            int rows;

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    DELETE FROM NOTIFICATION
                    WHERE user_id = @user_id
                    AND is_read = 1";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();
                rows = cmd.ExecuteNonQuery();
            }

            LoadNotifications();
            LoadNotificationStats();

            if (rows > 0)
            {
                ShowSuccess("Read notifications deleted successfully.");
            }
            else
            {
                ShowInfo("No read notifications to delete.");
            }
        }

        protected void rptNotifications_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int notificationId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "Read")
            {
                MarkAsRead(notificationId);
                ShowSuccess("Notification marked as read.");
            }
            else if (e.CommandName == "Delete")
            {
                DeleteNotification(notificationId);
                ShowSuccess("Notification deleted.");
            }

            LoadNotifications();
            LoadNotificationStats();
        }

        private void MarkAsRead(int notificationId)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    UPDATE NOTIFICATION
                    SET is_read = 1
                    WHERE notification_id = @notification_id
                    AND user_id = @user_id";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@notification_id", notificationId);
                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void DeleteNotification(int notificationId)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    DELETE FROM NOTIFICATION
                    WHERE notification_id = @notification_id
                    AND user_id = @user_id";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@notification_id", notificationId);
                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();
                cmd.ExecuteNonQuery();
            }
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
            lblMessage.CssClass = "fw-bold d-block mb-3 text-center text-success";
        }

        private void ShowInfo(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "fw-bold d-block mb-3 text-center text-muted";
        }
    }
}