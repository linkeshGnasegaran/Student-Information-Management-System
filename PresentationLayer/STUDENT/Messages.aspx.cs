using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text;

namespace Student_Information_Management_System.STUDENT
{
    public partial class Messages : System.Web.UI.Page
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
                Response.Redirect("~/PresentationLayer/STUDENT/LoginPage.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadContacts();
            }

            string chatAction = Request.Form["chatAction"];

            if (!string.IsNullOrWhiteSpace(chatAction))
            {
                HandleChatAction(chatAction);
            }
        }

        protected override void OnPreRender(EventArgs e)
        {
            base.OnPreRender(e);

            bool editMode =
                ViewState["EditMessageID"] != null;

            pnlEditMode.Visible =
                editMode;

            btnSend.Text =
                editMode ? "Update" : "Send";

            hfEditMessageID.Value =
                editMode
                ? ViewState["EditMessageID"].ToString()
                : "";
        }

        private void LoadContacts()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT
                    user_id,
                    username AS display_name,
                    role
                FROM [USER]
                WHERE user_id <> @user_id
                AND is_active = 1
                ORDER BY role, username";

                SqlDataAdapter da =
                    new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue(
                    "@user_id",
                    UserID);

                DataTable dt =
                    new DataTable();

                da.Fill(dt);

                rptContacts.DataSource =
                    dt;

                rptContacts.DataBind();
            }
        }

        protected void btnSearchUser_Click(
            object sender,
            EventArgs e)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT
                    user_id,
                    username AS display_name,
                    role
                FROM [USER]
                WHERE user_id <> @user_id
                AND is_active = 1
                AND username LIKE '%' + @search + '%'
                ORDER BY username";

                SqlDataAdapter da =
                    new SqlDataAdapter(q, con);

                da.SelectCommand.Parameters.AddWithValue(
                    "@user_id",
                    UserID);

                da.SelectCommand.Parameters.AddWithValue(
                    "@search",
                    txtSearchUser.Text.Trim());

                DataTable dt =
                    new DataTable();

                da.Fill(dt);

                rptContacts.DataSource =
                    dt;

                rptContacts.DataBind();
            }
        }

        protected void rptContacts_ItemCommand(
            object source,
            System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "OpenChat")
            {
                hfReceiverID.Value =
                    e.CommandArgument.ToString();

                ClearEditMode();

                LoadReceiverDetails();

                MarkMessagesAsRead();

                LoadConversation();

                lblMessage.Text = "";
            }
        }

        private void LoadReceiverDetails()
        {
            if (string.IsNullOrEmpty(hfReceiverID.Value))
            {
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT
                    username,
                    role
                FROM [USER]
                WHERE user_id = @id";

                SqlCommand cmd =
                    new SqlCommand(q, con);

                cmd.Parameters.AddWithValue(
                    "@id",
                    hfReceiverID.Value);

                con.Open();

                SqlDataReader dr =
                    cmd.ExecuteReader();

                if (dr.Read())
                {
                    lblChatName.Text =
                        dr["username"].ToString();

                    lblChatRole.Text =
                        dr["role"].ToString();
                }
            }
        }

        private void LoadConversation()
        {
            if (string.IsNullOrEmpty(hfReceiverID.Value))
            {
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT
                    message_id,
                    sender_user_id,
                    receiver_user_id,
                    subject,
                    message_body,
                    is_read,
                    sent_at,
                    edited_at,
                    is_deleted
                FROM MESSAGE
                WHERE
                (
                    sender_user_id = @me
                    AND receiver_user_id = @other
                )
                OR
                (
                    sender_user_id = @other
                    AND receiver_user_id = @me
                )
                ORDER BY sent_at";

                SqlCommand cmd =
                    new SqlCommand(q, con);

                cmd.Parameters.AddWithValue(
                    "@me",
                    UserID);

                cmd.Parameters.AddWithValue(
                    "@other",
                    hfReceiverID.Value);

                con.Open();

                SqlDataReader dr =
                    cmd.ExecuteReader();

                StringBuilder sb =
                    new StringBuilder();

                while (dr.Read())
                {
                    int messageId =
                        Convert.ToInt32(dr["message_id"]);

                    bool mine =
                        Convert.ToInt32(dr["sender_user_id"])
                        == UserID;

                    bool isRead =
                        Convert.ToBoolean(dr["is_read"]);

                    bool isDeleted =
                        Convert.ToBoolean(dr["is_deleted"]);

                    DateTime sentAt =
                        Convert.ToDateTime(dr["sent_at"]);

                    bool edited =
                        dr["edited_at"] != DBNull.Value;

                    bool canChange =
                        mine &&
                        !isDeleted &&
                        DateTime.Now.Subtract(sentAt).TotalSeconds <= 300;

                    string bubbleClass =
                        mine
                        ? "bubble bubble-me"
                        : "bubble bubble-other";

                    sb.Append("<div class='");
                    sb.Append(bubbleClass);
                    sb.Append("'>");

                    if (isDeleted)
                    {
                        sb.Append("<span class='deleted-message'>");
                        sb.Append("This message was deleted.");
                        sb.Append("</span>");
                    }
                    else
                    {
                        string messageText =
                            dr["message_body"] == DBNull.Value
                            ? ""
                            : dr["message_body"].ToString();

                        sb.Append(
                            Server.HtmlEncode(messageText)
                            .Replace("\n", "<br/>"));
                    }

                    sb.Append("<div class='bubble-time'>");

                    sb.Append(
                        sentAt.ToString("dd MMM yyyy HH:mm"));

                    if (edited && !isDeleted)
                    {
                        sb.Append(" <span class='edited-label'>edited</span>");
                    }

                    if (mine && !isDeleted)
                    {
                        if (isRead)
                        {
                            sb.Append(" <span class='message-status'><i class='bi bi-check2-all'></i> Seen</span>");
                        }
                        else
                        {
                            sb.Append(" <span class='message-status'><i class='bi bi-check2'></i> Delivered</span>");
                        }
                    }

                    sb.Append("</div>");

                    if (canChange)
                    {
                        sb.Append("<div class='message-actions'>");

                        sb.Append("<button type='submit' name='chatAction' value='edit:");
                        sb.Append(messageId);
                        sb.Append("' class='btn btn-light btn-sm'>");
                        sb.Append("<i class='bi bi-pencil-square'></i> Edit");
                        sb.Append("</button>");

                        sb.Append("<button type='submit' name='chatAction' value='delete:");
                        sb.Append(messageId);
                        sb.Append("' class='btn btn-outline-light btn-sm' ");
                        sb.Append("onclick=\"return confirm('Delete this message? You can only delete within 5 minutes.');\">");
                        sb.Append("<i class='bi bi-trash'></i> Delete");
                        sb.Append("</button>");

                        sb.Append("</div>");
                    }
                    else if (mine && !isDeleted)
                    {
                        sb.Append("<div class='message-lock'>");
                        sb.Append("<i class='bi bi-lock-fill'></i> Locked after 5 minutes");
                        sb.Append("</div>");
                    }

                    sb.Append("</div>");
                }

                litChat.Text =
                    sb.ToString();
            }
        }

        protected void btnSend_Click(
            object sender,
            EventArgs e)
        {
            if (string.IsNullOrEmpty(hfReceiverID.Value))
            {
                ShowError("Please select a contact.");
                return;
            }

            if (string.IsNullOrWhiteSpace(txtMessage.Text))
            {
                ShowError("Message cannot be empty.");
                return;
            }

            if (ViewState["EditMessageID"] != null)
            {
                UpdateMessage();
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                INSERT INTO MESSAGE
                (
                    sender_user_id,
                    receiver_user_id,
                    subject,
                    message_body,
                    is_read,
                    sent_at
                )
                VALUES
                (
                    @sender,
                    @receiver,
                    @subject,
                    @body,
                    0,
                    GETDATE()
                )";

                SqlCommand cmd =
                    new SqlCommand(q, con);

                cmd.Parameters.AddWithValue(
                    "@sender",
                    UserID);

                cmd.Parameters.AddWithValue(
                    "@receiver",
                    hfReceiverID.Value);

                cmd.Parameters.AddWithValue(
                    "@subject",
                    "Chat Message");

                cmd.Parameters.AddWithValue(
                    "@body",
                    txtMessage.Text.Trim());

                con.Open();

                cmd.ExecuteNonQuery();
            }

            txtMessage.Text = "";

            ClearEditMode();

            LoadReceiverDetails();

            LoadConversation();

            lblMessage.Text = "";
        }

        private void UpdateMessage()
        {
            int messageId =
                Convert.ToInt32(ViewState["EditMessageID"]);

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                UPDATE MESSAGE
                SET
                    message_body = @body,
                    edited_at = GETDATE()
                WHERE message_id = @message_id
                AND sender_user_id = @sender
                AND is_deleted = 0
                AND DATEDIFF(SECOND, sent_at, GETDATE()) <= 300";

                SqlCommand cmd =
                    new SqlCommand(q, con);

                cmd.Parameters.AddWithValue(
                    "@body",
                    txtMessage.Text.Trim());

                cmd.Parameters.AddWithValue(
                    "@message_id",
                    messageId);

                cmd.Parameters.AddWithValue(
                    "@sender",
                    UserID);

                con.Open();

                int rows =
                    cmd.ExecuteNonQuery();

                if (rows == 0)
                {
                    ShowError("You can edit only your own message within 5 minutes.");
                }
                else
                {
                    lblMessage.Text =
                        "Message updated.";

                    lblMessage.CssClass =
                        "d-block text-success text-center fw-bold mb-3";
                }
            }

            txtMessage.Text = "";

            ClearEditMode();

            LoadReceiverDetails();

            LoadConversation();
        }

        private void DeleteMessage(int messageId)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                UPDATE MESSAGE
                SET
                    is_deleted = 1,
                    message_body = 'This message was deleted.',
                    edited_at = NULL
                WHERE message_id = @message_id
                AND sender_user_id = @sender
                AND is_deleted = 0
                AND DATEDIFF(SECOND, sent_at, GETDATE()) <= 300";

                SqlCommand cmd =
                    new SqlCommand(q, con);

                cmd.Parameters.AddWithValue(
                    "@message_id",
                    messageId);

                cmd.Parameters.AddWithValue(
                    "@sender",
                    UserID);

                con.Open();

                int rows =
                    cmd.ExecuteNonQuery();

                if (rows == 0)
                {
                    ShowError("You can delete only your own message within 5 minutes.");
                }
                else
                {
                    lblMessage.Text =
                        "Message deleted.";

                    lblMessage.CssClass =
                        "d-block text-success text-center fw-bold mb-3";
                }
            }

            ClearEditMode();

            LoadReceiverDetails();

            LoadConversation();
        }

        private void PrepareEditMessage(int messageId)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                SELECT message_body
                FROM MESSAGE
                WHERE message_id = @message_id
                AND sender_user_id = @sender
                AND is_deleted = 0
                AND DATEDIFF(SECOND, sent_at, GETDATE()) <= 300";

                SqlCommand cmd =
                    new SqlCommand(q, con);

                cmd.Parameters.AddWithValue(
                    "@message_id",
                    messageId);

                cmd.Parameters.AddWithValue(
                    "@sender",
                    UserID);

                con.Open();

                object result =
                    cmd.ExecuteScalar();

                if (result == null)
                {
                    ShowError("You can edit only your own message within 5 minutes.");
                    ClearEditMode();
                }
                else
                {
                    ViewState["EditMessageID"] =
                        messageId;

                    txtMessage.Text =
                        result.ToString();

                    lblMessage.Text =
                        "Edit your message below, then click Update.";

                    lblMessage.CssClass =
                        "d-block text-primary text-center fw-bold mb-3";
                }
            }

            LoadReceiverDetails();

            LoadConversation();
        }

        private void HandleChatAction(string action)
        {
            string[] parts =
                action.Split(':');

            if (parts.Length != 2)
            {
                return;
            }

            int messageId;

            if (!int.TryParse(parts[1], out messageId))
            {
                return;
            }

            if (parts[0] == "edit")
            {
                PrepareEditMessage(messageId);
            }
            else if (parts[0] == "delete")
            {
                DeleteMessage(messageId);
            }
        }

        protected void btnCancelEdit_Click(
            object sender,
            EventArgs e)
        {
            txtMessage.Text = "";

            ClearEditMode();

            LoadReceiverDetails();

            LoadConversation();

            lblMessage.Text = "";
        }

        private void MarkMessagesAsRead()
        {
            if (string.IsNullOrEmpty(hfReceiverID.Value))
            {
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                UPDATE MESSAGE
                SET is_read = 1
                WHERE sender_user_id = @other
                AND receiver_user_id = @me";

                SqlCommand cmd =
                    new SqlCommand(q, con);

                cmd.Parameters.AddWithValue(
                    "@other",
                    hfReceiverID.Value);

                cmd.Parameters.AddWithValue(
                    "@me",
                    UserID);

                con.Open();

                cmd.ExecuteNonQuery();
            }
        }

        private void ClearEditMode()
        {
            ViewState["EditMessageID"] =
                null;

            hfEditMessageID.Value =
                "";
        }

        private void ShowError(string text)
        {
            lblMessage.Text =
                text;

            lblMessage.CssClass =
                "d-block text-danger text-center fw-bold mb-3";
        }

        protected void btnLogout_Click(
            object sender,
            EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("~/PresentationLayer/STUDENT/LoginPage.aspx");
        }
    }
}