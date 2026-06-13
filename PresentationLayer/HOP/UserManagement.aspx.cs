using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.HOP
{
    public partial class UserManagement : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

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
                LoadStatistics();
                LoadUsers();
            }
        }

        private void LoadStatistics()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                lblTotalUsers.Text = GetValue(con, "SELECT COUNT(*) FROM [USER]");
                lblStudents.Text = GetValue(con, "SELECT COUNT(*) FROM [USER] WHERE role='STUDENT'");
                lblLecturers.Text = GetValue(con, "SELECT COUNT(*) FROM [USER] WHERE role='LECTURER'");
                lblInactiveUsers.Text = GetValue(con, "SELECT COUNT(*) FROM [USER] WHERE is_active=0");
            }
        }

        private string GetValue(SqlConnection con, string query)
        {
            SqlCommand cmd = new SqlCommand(query, con);
            object result = cmd.ExecuteScalar();

            if (result == null || result == DBNull.Value)
                return "0";

            return result.ToString();
        }

        private void LoadUsers()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string search = txtSearch.Text.Trim();
                string role = ddlRole.SelectedValue;
                string status = ddlStatus.SelectedValue;

                string q = @"
                    SELECT
                        user_id,
                        username,
                        email,
                        role,
                        CASE
                            WHEN is_active=1 THEN 'Active'
                            ELSE 'Inactive'
                        END AS status_text,
                        created_at
                    FROM [USER]
                    WHERE
                    (
                        @search = ''
                        OR username LIKE @searchLike
                        OR email LIKE @searchLike
                        OR role LIKE @searchLike
                    )";

                if (role != "All")
                {
                    q += " AND role=@role";
                }

                if (status == "Active")
                {
                    q += " AND is_active=1";
                }
                else if (status == "Inactive")
                {
                    q += " AND is_active=0";
                }

                q += " ORDER BY role, username";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@search", search);
                cmd.Parameters.AddWithValue("@searchLike", "%" + search + "%");

                if (role != "All")
                {
                    cmd.Parameters.AddWithValue("@role", role);
                }

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvUsers.DataSource = dt;
                gvUsers.DataBind();
            }
        }

        protected void gvUsers_SelectedIndexChanged(object sender, EventArgs e)
        {
            GridViewRow row = gvUsers.SelectedRow;

            hfUserID.Value = gvUsers.DataKeys[row.RowIndex].Value.ToString();

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT
                        user_id,
                        username,
                        email,
                        role,
                        is_active,
                        created_at
                    FROM [USER]
                    WHERE user_id=@user_id", con);

                cmd.Parameters.AddWithValue("@user_id", hfUserID.Value);

                con.Open();
                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    txtUserID.Text = dr["user_id"].ToString();
                    txtUsername.Text = dr["username"].ToString();
                    txtEmail.Text = dr["email"].ToString();
                    txtRole.Text = dr["role"].ToString();

                    bool active = Convert.ToBoolean(dr["is_active"]);
                    txtStatus.Text = active ? "Active" : "Inactive";

                    txtCreatedAt.Text =
                        Convert.ToDateTime(dr["created_at"]).ToString("yyyy-MM-dd HH:mm");
                }
            }

            lblMessage.Text = "User selected.";
            lblMessage.CssClass = "text-primary fw-bold";
        }

        protected void btnActivate_Click(object sender, EventArgs e)
        {
            ChangeStatus(1);
        }

        protected void btnDeactivate_Click(object sender, EventArgs e)
        {
            ChangeStatus(0);
        }

        private void ChangeStatus(int status)
        {
            if (string.IsNullOrEmpty(hfUserID.Value))
            {
                ShowError("Please select a user first.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    UPDATE [USER]
                    SET is_active=@status
                    WHERE user_id=@user_id", con);

                cmd.Parameters.AddWithValue("@status", status);
                cmd.Parameters.AddWithValue("@user_id", hfUserID.Value);

                con.Open();
                cmd.ExecuteNonQuery();
            }

            lblMessage.Text = status == 1
                ? "User activated successfully."
                : "User deactivated successfully.";

            lblMessage.CssClass = "text-success fw-bold";

            ClearForm();
            LoadStatistics();
            LoadUsers();
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadUsers();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            ddlRole.SelectedIndex = 0;
            ddlStatus.SelectedIndex = 0;
            LoadUsers();
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ClearForm();
            lblMessage.Text = "";
        }

        private void ClearForm()
        {
            hfUserID.Value = "";
            txtUserID.Text = "";
            txtUsername.Text = "";
            txtEmail.Text = "";
            txtRole.Text = "";
            txtStatus.Text = "";
            txtCreatedAt.Text = "";
        }

        private void ShowError(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "text-danger fw-bold";
        }
    }
}