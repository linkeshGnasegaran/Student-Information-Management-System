using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Net.Mail;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

namespace Student_Information_Management_System.LECTURER
{
    public partial class MyProfile : System.Web.UI.Page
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
                LoadProfile();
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

        private void LoadProfile()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT
                        l.staff_id,
                        l.full_name,
                        l.nric_passport,
                        l.specialisation,
                        l.hire_date,
                        l.status,
                        u.email,
                        ISNULL(u.theme_preference,'Light') AS theme_preference
                    FROM LECTURER l
                    INNER JOIN [USER] u
                        ON l.user_id=u.user_id
                    WHERE l.lecturer_id=@lecturer_id
                    AND l.user_id=@user_id", con);

                cmd.Parameters.AddWithValue("@lecturer_id", LecturerID);
                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();

                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    txtStaffID.Text = dr["staff_id"].ToString();
                    txtFullName.Text = dr["full_name"].ToString();
                    txtNRIC.Text = MaskNRIC(dr["nric_passport"].ToString());
                    txtEmail.Text = dr["email"].ToString();
                    txtSpecialisation.Text = dr["specialisation"].ToString();
                    txtStatus.Text = dr["status"].ToString();

                    if (dr["hire_date"] != DBNull.Value)
                    {
                        txtHireDate.Text =
                            Convert.ToDateTime(dr["hire_date"]).ToString("yyyy-MM-dd");
                    }

                    string theme = dr["theme_preference"].ToString();

                    if (ddlTheme.Items.FindByValue(theme) != null)
                    {
                        ddlTheme.SelectedValue = theme;
                        Session["Theme"] = theme;
                    }
                }
            }
        }

        protected void ddlTheme_SelectedIndexChanged(object sender, EventArgs e)
        {
            string theme = ddlTheme.SelectedValue;

            if (theme != "Light" && theme != "Dark" && theme != "System")
            {
                ShowError("Invalid theme selected.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    UPDATE [USER]
                    SET theme_preference=@theme
                    WHERE user_id=@user_id", con);

                cmd.Parameters.AddWithValue("@theme", theme);
                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();
                cmd.ExecuteNonQuery();
            }

            Session["Theme"] = theme;

            lblMessage.Text = "Theme preference saved.";
            lblMessage.CssClass = "text-success fw-bold";
        }

        protected void btnUpdateProfile_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtFullName.Text))
            {
                ShowError("Full name is required.");
                return;
            }

            if (txtFullName.Text.Trim().Length > 100)
            {
                ShowError("Full name cannot exceed 100 characters.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    UPDATE LECTURER
                    SET
                        full_name=@full_name,
                        specialisation=@specialisation
                    WHERE lecturer_id=@lecturer_id
                    AND user_id=@user_id", con);

                cmd.Parameters.AddWithValue("@full_name", txtFullName.Text.Trim());
                cmd.Parameters.AddWithValue("@specialisation", txtSpecialisation.Text.Trim());
                cmd.Parameters.AddWithValue("@lecturer_id", LecturerID);
                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();
                cmd.ExecuteNonQuery();
            }

            lblMessage.Text = "Profile updated successfully.";
            lblMessage.CssClass = "text-success fw-bold";
        }

        protected void btnRequestPasswordChange_Click(object sender, EventArgs e)
        {
            if (!ValidatePasswordInputs())
                return;

            string currentHash = HashPassword(txtCurrentPassword.Text.Trim());
            string newHash = HashPassword(txtNewPassword.Text.Trim());
            string token = GenerateVerificationCode();

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand checkCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM [USER]
                    WHERE user_id=@user_id
                    AND password_hash=@password_hash
                    AND is_active=1", con);

                checkCmd.Parameters.AddWithValue("@user_id", UserID);
                checkCmd.Parameters.AddWithValue("@password_hash", currentHash);

                if (Convert.ToInt32(checkCmd.ExecuteScalar()) == 0)
                {
                    ShowError("Current password is incorrect.");
                    return;
                }

                SqlCommand updateCmd = new SqlCommand(@"
                    UPDATE [USER]
                    SET
                        pending_password_hash=@pending_password_hash,
                        verification_token=@verification_token,
                        verification_expiry=DATEADD(MINUTE,10,GETDATE())
                    WHERE user_id=@user_id", con);

                updateCmd.Parameters.AddWithValue("@pending_password_hash", newHash);
                updateCmd.Parameters.AddWithValue("@verification_token", token);
                updateCmd.Parameters.AddWithValue("@user_id", UserID);

                updateCmd.ExecuteNonQuery();
            }

            SendVerificationEmail(txtEmail.Text.Trim(), token);

            lblMessage.Text = "Verification code sent to your email. Code expires in 10 minutes.";
            lblMessage.CssClass = "text-success fw-bold";
        }

        protected void btnVerifyPasswordChange_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtVerificationCode.Text))
            {
                ShowError("Please enter the verification code.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand cmd = new SqlCommand(@"
                    SELECT pending_password_hash
                    FROM [USER]
                    WHERE user_id=@user_id
                    AND verification_token=@token
                    AND verification_expiry >= GETDATE()
                    AND pending_password_hash IS NOT NULL", con);

                cmd.Parameters.AddWithValue("@user_id", UserID);
                cmd.Parameters.AddWithValue("@token", txtVerificationCode.Text.Trim());

                object pendingHash = cmd.ExecuteScalar();

                if (pendingHash == null || pendingHash == DBNull.Value)
                {
                    ShowError("Invalid or expired verification code.");
                    return;
                }

                SqlCommand updateCmd = new SqlCommand(@"
                    UPDATE [USER]
                    SET
                        password_hash=@password_hash,
                        pending_password_hash=NULL,
                        verification_token=NULL,
                        verification_expiry=NULL
                    WHERE user_id=@user_id", con);

                updateCmd.Parameters.AddWithValue("@password_hash", pendingHash.ToString());
                updateCmd.Parameters.AddWithValue("@user_id", UserID);

                updateCmd.ExecuteNonQuery();
            }

            txtCurrentPassword.Text = "";
            txtNewPassword.Text = "";
            txtConfirmPassword.Text = "";
            txtVerificationCode.Text = "";

            lblMessage.Text = "Password changed successfully.";
            lblMessage.CssClass = "text-success fw-bold";
        }

        private bool ValidatePasswordInputs()
        {
            if (string.IsNullOrWhiteSpace(txtCurrentPassword.Text) ||
                string.IsNullOrWhiteSpace(txtNewPassword.Text) ||
                string.IsNullOrWhiteSpace(txtConfirmPassword.Text))
            {
                ShowError("Please fill in all password fields.");
                return false;
            }

            if (txtNewPassword.Text != txtConfirmPassword.Text)
            {
                ShowError("New password and confirm password do not match.");
                return false;
            }

            if (txtNewPassword.Text.Length < 8)
            {
                ShowError("Password must be at least 8 characters.");
                return false;
            }

            if (!Regex.IsMatch(txtNewPassword.Text, @"[A-Z]") ||
                !Regex.IsMatch(txtNewPassword.Text, @"[a-z]") ||
                !Regex.IsMatch(txtNewPassword.Text, @"[0-9]") ||
                !Regex.IsMatch(txtNewPassword.Text, @"[\W_]"))
            {
                ShowError("Password must include uppercase, lowercase, number and symbol.");
                return false;
            }

            if (txtCurrentPassword.Text == txtNewPassword.Text)
            {
                ShowError("New password cannot be the same as current password.");
                return false;
            }

            return true;
        }

        private string HashPassword(string password)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(password));
                StringBuilder sb = new StringBuilder();

                foreach (byte b in bytes)
                {
                    sb.Append(b.ToString("x2"));
                }

                return sb.ToString();
            }
        }

        private string GenerateVerificationCode()
        {
            Random rnd = new Random();
            return rnd.Next(100000, 999999).ToString();
        }

        private void SendVerificationEmail(string email, string code)
        {
            MailMessage mail = new MailMessage();
            mail.To.Add(email);
            mail.Subject = "SIMS Password Change Verification Code";
            mail.Body =
                "Your SIMS password change verification code is: " + code +
                "\n\nThis code will expire in 10 minutes." +
                "\n\nIf you did not request this, please contact HOP/Admin immediately.";

            SmtpClient smtp = new SmtpClient();
            smtp.Send(mail);
        }

        private string MaskNRIC(string nric)
        {
            if (string.IsNullOrWhiteSpace(nric))
                return "";

            if (nric.Length <= 4)
                return "****";

            return new string('*', nric.Length - 4) +
                   nric.Substring(nric.Length - 4);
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

            Response.Redirect("~/PresentationLayer/LECTURER/LoginPage.aspx");
        }
    }
}