using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Net.Mail;
using System.Text.RegularExpressions;

namespace Student_Information_Management_System.HOP
{
    public partial class MyProfile : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

        private int UserID
        {
            get
            {
                if (Session["UserID"] == null)
                {
                    return 1;
                }

                return Convert.ToInt32(Session["UserID"]);
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null ||
                Session["Role"].ToString() != "HOP_ADMIN")
            {
                Response.Redirect("~/PresentationLayer/HOP/LoginPage.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadProfile();
            }
        }

        private void LoadProfile()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT 
                        user_id,
                        username,
                        email,
                        role,
                        is_active,
                        created_at,
                        ISNULL(theme_preference, 'Light') AS theme_preference
                    FROM [USER]
                    WHERE user_id=@user_id", con);

                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();

                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    txtUserID.Text = dr["user_id"].ToString();
                    txtUsername.Text = dr["username"].ToString();
                    txtCurrentEmail.Text = dr["email"].ToString();
                    txtRole.Text = "Head of Programme";

                    bool active = Convert.ToBoolean(dr["is_active"]);
                    txtStatus.Text = active ? "Active" : "Inactive";

                    txtCreatedAt.Text =
                        Convert.ToDateTime(dr["created_at"]).ToString("yyyy-MM-dd HH:mm");

                    string theme = dr["theme_preference"].ToString();

                    if (ddlTheme.Items.FindByValue(theme) != null)
                    {
                        ddlTheme.SelectedValue = theme;
                    }
                }
                else
                {
                    txtUserID.Text = UserID.ToString();
                    txtUsername.Text = "hopadmin";
                    txtRole.Text = "Head of Programme";
                    txtCurrentEmail.Text = "Not available";
                    txtStatus.Text = "Active";
                    txtCreatedAt.Text = DateTime.Now.ToString("yyyy-MM-dd HH:mm");

                    if (ddlTheme.Items.FindByValue("Light") != null)
                    {
                        ddlTheme.SelectedValue = "Light";
                    }
                }
            }
        }

        protected void btnSaveTheme_Click(object sender, EventArgs e)
        {
            string theme = ddlTheme.SelectedValue;

            if (theme != "Light" &&
                theme != "Dark" &&
                theme != "System")
            {
                ShowError("Invalid theme selected.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand checkCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM [USER]
                    WHERE user_id=@user_id", con);

                checkCmd.Parameters.AddWithValue("@user_id", UserID);

                int exists = Convert.ToInt32(checkCmd.ExecuteScalar());

                if (exists > 0)
                {
                    SqlCommand cmd = new SqlCommand(@"
                        UPDATE [USER]
                        SET theme_preference=@theme
                        WHERE user_id=@user_id", con);

                    cmd.Parameters.AddWithValue("@theme", theme);
                    cmd.Parameters.AddWithValue("@user_id", UserID);

                    cmd.ExecuteNonQuery();
                }
            }

            lblMessage.Text = "Theme saved successfully.";
            lblMessage.CssClass = "text-success fw-bold";
        }

        protected void btnSendCode_Click(object sender, EventArgs e)
        {
            string newEmail = txtNewEmail.Text.Trim();

            if (!Regex.IsMatch(newEmail, @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
            {
                ShowError("Please enter a valid email address.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand checkEmailCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM [USER]
                    WHERE email=@email
                    AND user_id<>@user_id", con);

                checkEmailCmd.Parameters.AddWithValue("@email", newEmail);
                checkEmailCmd.Parameters.AddWithValue("@user_id", UserID);

                if (Convert.ToInt32(checkEmailCmd.ExecuteScalar()) > 0)
                {
                    ShowError("This email is already used by another user.");
                    return;
                }

                string code = GenerateCode();

                SqlCommand updateCmd = new SqlCommand(@"
                    UPDATE [USER]
                    SET 
                        verification_token=@token,
                        verification_expiry=DATEADD(MINUTE,10,GETDATE())
                    WHERE user_id=@user_id", con);

                updateCmd.Parameters.AddWithValue("@token", code);
                updateCmd.Parameters.AddWithValue("@user_id", UserID);

                int rows = updateCmd.ExecuteNonQuery();

                if (rows == 0)
                {
                    Session["PendingHOPCode"] = code;
                }

                Session["PendingHOPEmail"] = newEmail;

                SendVerificationEmail(newEmail, code);
            }

            lblMessage.Text = "Verification code sent to the new email.";
            lblMessage.CssClass = "text-success fw-bold";
        }

        protected void btnVerifyEmail_Click(object sender, EventArgs e)
        {
            if (Session["PendingHOPEmail"] == null)
            {
                ShowError("Please request a verification code first.");
                return;
            }

            string code = txtVerificationCode.Text.Trim();

            if (string.IsNullOrWhiteSpace(code))
            {
                ShowError("Please enter verification code.");
                return;
            }

            string newEmail = Session["PendingHOPEmail"].ToString();

            bool validCode = false;

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand checkCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM [USER]
                    WHERE user_id=@user_id
                    AND verification_token=@token
                    AND verification_expiry >= GETDATE()", con);

                checkCmd.Parameters.AddWithValue("@user_id", UserID);
                checkCmd.Parameters.AddWithValue("@token", code);

                int validFromDb = Convert.ToInt32(checkCmd.ExecuteScalar());

                if (validFromDb > 0)
                {
                    validCode = true;
                }
                else if (Session["PendingHOPCode"] != null &&
                         Session["PendingHOPCode"].ToString() == code)
                {
                    validCode = true;
                }

                if (!validCode)
                {
                    ShowError("Invalid or expired verification code.");
                    return;
                }

                SqlCommand updateCmd = new SqlCommand(@"
                    UPDATE [USER]
                    SET 
                        email=@email,
                        email_verified=1,
                        verification_token=NULL,
                        verification_expiry=NULL
                    WHERE user_id=@user_id", con);

                updateCmd.Parameters.AddWithValue("@email", newEmail);
                updateCmd.Parameters.AddWithValue("@user_id", UserID);

                updateCmd.ExecuteNonQuery();
            }

            Session["PendingHOPEmail"] = null;
            Session["PendingHOPCode"] = null;

            txtNewEmail.Text = "";
            txtVerificationCode.Text = "";

            lblMessage.Text = "Email updated successfully.";
            lblMessage.CssClass = "text-success fw-bold";

            LoadProfile();
        }

        private string GenerateCode()
        {
            Random rnd = new Random();
            return rnd.Next(100000, 999999).ToString();
        }

        private void SendVerificationEmail(string email, string code)
        {
            MailMessage mail = new MailMessage();

            mail.To.Add(email);
            mail.Subject = "SIMS HOP Email Verification Code";
            mail.Body =
                "Your SIMS HOP email verification code is: " + code +
                "\n\nThis code expires in 10 minutes.";

            SmtpClient smtp = new SmtpClient();
            smtp.Send(mail);
        }

        private void ShowError(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "text-danger fw-bold";
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("~/PresentationLayer/HOP/LoginPage.aspx");
        }
    }
}