using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Text.RegularExpressions;

namespace Student_Information_Management_System.STUDENT
{
    public partial class MyProfile : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

        private int StudentID
        {
            get { return Convert.ToInt32(Session["StudentID"]); }
        }

        private int UserID
        {
            get { return Convert.ToInt32(Session["UserID"]); }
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
                LoadProfile();
            }
        }

        private void LoadProfile()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        s.full_name,
                        s.matric_number,
                        s.nric_passport,
                        s.date_of_birth,
                        s.admission_year,
                        s.status,
                        s.cgpa,
                        ISNULL(s.phone_number, '') AS phone_number,
                        p.programme_name,
                        u.email,
                        u.email_verified
                    FROM STUDENT s
                    INNER JOIN PROGRAMME p
                        ON s.programme_id = p.programme_id
                    INNER JOIN [USER] u
                        ON s.user_id = u.user_id
                    WHERE s.student_id = @student_id
                    AND u.user_id = @user_id";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);
                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();

                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    txtFullName.Text = dr["full_name"].ToString();
                    txtMatric.Text = dr["matric_number"].ToString();
                    txtNRIC.Text = dr["nric_passport"].ToString();

                    txtDOB.Text =
                        dr["date_of_birth"] == DBNull.Value
                        ? ""
                        : Convert.ToDateTime(dr["date_of_birth"]).ToString("yyyy-MM-dd");

                    txtProgramme.Text = dr["programme_name"].ToString();
                    txtStatus.Text = dr["status"].ToString();
                    txtAdmissionYear.Text = dr["admission_year"].ToString();

                    txtCGPA.Text =
                        dr["cgpa"] == DBNull.Value
                        ? "0.00"
                        : Convert.ToDecimal(dr["cgpa"]).ToString("0.00");

                    txtEmail.Text = dr["email"].ToString();
                    txtPhone.Text = dr["phone_number"].ToString();

                    bool verified = Convert.ToBoolean(dr["email_verified"]);

                    lblEmailVerified.Text = verified ? "Verified" : "Not Verified";
                    lblEmailVerified.CssClass = verified ? "text-success" : "text-danger";

                    decimal cgpa = 0;
                    decimal.TryParse(txtCGPA.Text, out cgpa);

                    lblStanding.Text =
                        cgpa < 2.00m || txtStatus.Text != "Active"
                        ? "Attention Required"
                        : "Good Standing";

                    lblStanding.CssClass =
                        cgpa < 2.00m || txtStatus.Text != "Active"
                        ? "text-danger"
                        : "text-success";
                }
            }
        }

        protected void btnUpdateContact_Click(object sender, EventArgs e)
        {
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();

            if (!IsValidEmail(email))
            {
                ShowError("Please enter a valid email address.");
                return;
            }

            if (!string.IsNullOrWhiteSpace(phone) &&
                !Regex.IsMatch(phone, @"^[0-9+\-\s]{8,20}$"))
            {
                ShowError("Please enter a valid phone number.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand checkEmail = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM [USER]
                    WHERE email = @email
                    AND user_id <> @user_id", con);

                checkEmail.Parameters.AddWithValue("@email", email);
                checkEmail.Parameters.AddWithValue("@user_id", UserID);

                int exists = Convert.ToInt32(checkEmail.ExecuteScalar());

                if (exists > 0)
                {
                    ShowError("This email is already used by another account.");
                    return;
                }

                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    SqlCommand updateUser = new SqlCommand(@"
                        UPDATE [USER]
                        SET email = @email,
                            email_verified = 0
                        WHERE user_id = @user_id", con, tx);

                    updateUser.Parameters.AddWithValue("@email", email);
                    updateUser.Parameters.AddWithValue("@user_id", UserID);
                    updateUser.ExecuteNonQuery();

                    SqlCommand updateStudent = new SqlCommand(@"
                        UPDATE STUDENT
                        SET phone_number = @phone
                        WHERE student_id = @student_id", con, tx);

                    updateStudent.Parameters.AddWithValue("@phone", phone);
                    updateStudent.Parameters.AddWithValue("@student_id", StudentID);
                    updateStudent.ExecuteNonQuery();

                    SqlCommand log = new SqlCommand(@"
                        INSERT INTO TRANSACTION_LOG
                        (user_id, action_type, table_name, record_id, description)
                        VALUES
                        (@user_id, 'UPDATE_PROFILE', 'STUDENT', @student_id,
                         'Student updated contact profile')", con, tx);

                    log.Parameters.AddWithValue("@user_id", UserID);
                    log.Parameters.AddWithValue("@student_id", StudentID);
                    log.ExecuteNonQuery();

                    tx.Commit();

                    ShowSuccess("Contact details updated successfully. Please verify your email again.");
                    LoadProfile();
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError("Profile update failed: " + ex.Message);
                }
            }
        }

        protected void btnChangePassword_Click(object sender, EventArgs e)
        {
            string currentPassword = txtCurrentPassword.Text.Trim();
            string newPassword = txtNewPassword.Text.Trim();
            string confirmPassword = txtConfirmPassword.Text.Trim();

            if (string.IsNullOrWhiteSpace(currentPassword))
            {
                ShowError("Please enter your current password.");
                return;
            }

            if (!ValidatePassword(newPassword, confirmPassword))
            {
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT password_hash
                    FROM [USER]
                    WHERE user_id = @user_id
                    AND role = 'STUDENT'";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@user_id", UserID);

                con.Open();

                object result = cmd.ExecuteScalar();

                if (result == null)
                {
                    ShowError("Account not found.");
                    return;
                }

                string storedHash = result.ToString();

                bool passwordValid = false;

                try
                {
                    passwordValid = BCrypt.Net.BCrypt.Verify(currentPassword, storedHash);
                }
                catch
                {
                    passwordValid = false;
                }

                if (!passwordValid)
                {
                    ShowError("Current password is incorrect.");
                    return;
                }

                string newHash = BCrypt.Net.BCrypt.HashPassword(newPassword);

                SqlCommand update = new SqlCommand(@"
                    UPDATE [USER]
                    SET password_hash = @password_hash
                    WHERE user_id = @user_id", con);

                update.Parameters.AddWithValue("@password_hash", newHash);
                update.Parameters.AddWithValue("@user_id", UserID);
                update.ExecuteNonQuery();

                SqlCommand log = new SqlCommand(@"
                    INSERT INTO TRANSACTION_LOG
                    (user_id, action_type, table_name, record_id, description)
                    VALUES
                    (@user_id, 'CHANGE_PASSWORD', '[USER]', @user_id,
                     'Student changed account password')", con);

                log.Parameters.AddWithValue("@user_id", UserID);
                log.ExecuteNonQuery();

                txtCurrentPassword.Text = "";
                txtNewPassword.Text = "";
                txtConfirmPassword.Text = "";

                ShowSuccess("Password changed successfully.");
            }
        }

        protected void btnBackDashboard_Click(object sender, EventArgs e)
        {
            Response.Redirect("StudentDashboard.aspx");
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("LoginPage.aspx");
        }

        private bool ValidatePassword(string password, string confirmPassword)
        {
            if (string.IsNullOrWhiteSpace(password))
            {
                ShowError("Please enter a new password.");
                return false;
            }

            if (password != confirmPassword)
            {
                ShowError("New password and confirm password do not match.");
                return false;
            }

            if (password.Length < 8)
            {
                ShowError("Password must be at least 8 characters.");
                return false;
            }

            if (!Regex.IsMatch(password, "[A-Z]"))
            {
                ShowError("Password must contain at least one uppercase letter.");
                return false;
            }

            if (!Regex.IsMatch(password, "[a-z]"))
            {
                ShowError("Password must contain at least one lowercase letter.");
                return false;
            }

            if (!Regex.IsMatch(password, "[0-9]"))
            {
                ShowError("Password must contain at least one number.");
                return false;
            }

            if (!Regex.IsMatch(password, @"[\W_]"))
            {
                ShowError("Password must contain at least one special character.");
                return false;
            }

            return true;
        }

        private bool IsValidEmail(string email)
        {
            if (string.IsNullOrWhiteSpace(email))
                return false;

            return Regex.IsMatch(
                email,
                @"^[^@\s]+@[^@\s]+\.[^@\s]+$");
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