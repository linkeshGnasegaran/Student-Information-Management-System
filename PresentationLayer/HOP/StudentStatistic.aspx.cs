using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text;

namespace Student_Information_Management_System.HOP
{
    public partial class StudentStatistic : System.Web.UI.Page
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
                LoadTopStudents();
                LoadRiskStudents();
                LoadCharts();
            }
        }

        private void LoadStatistics()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                lblTotalStudents.Text =
                    GetValue(con, "SELECT COUNT(*) FROM STUDENT");

                lblActiveStudents.Text =
                    GetValue(con, "SELECT COUNT(*) FROM STUDENT WHERE status='Active'");

                lblAverageCGPA.Text =
                    GetValue(con, "SELECT ISNULL(CAST(AVG(cgpa) AS DECIMAL(4,2)),0) FROM STUDENT");

                lblRiskStudents.Text =
                    GetValue(con, "SELECT COUNT(*) FROM STUDENT WHERE cgpa < 2.00");
            }
        }

        private string GetValue(SqlConnection con, string query)
        {
            try
            {
                SqlCommand cmd = new SqlCommand(query, con);
                object result = cmd.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                    return "0";

                return result.ToString();
            }
            catch
            {
                return "0";
            }
        }

        private void LoadTopStudents()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT TOP 10
                        student_id,
                        full_name,
                        matric_number,
                        cgpa,
                        status
                    FROM STUDENT
                    ORDER BY cgpa DESC";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                DataTable dt = new DataTable();

                da.Fill(dt);

                gvTopStudents.DataSource = dt;
                gvTopStudents.DataBind();
            }
        }

        private void LoadRiskStudents()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        student_id,
                        full_name,
                        matric_number,
                        cgpa,
                        status
                    FROM STUDENT
                    WHERE cgpa < 2.00
                    ORDER BY cgpa ASC";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                DataTable dt = new DataTable();

                da.Fill(dt);

                gvRiskStudents.DataSource = dt;
                gvRiskStudents.DataBind();
            }
        }

        private void LoadCharts()
        {
            int active = 0;
            int inactive = 0;

            int cgpaRisk = 0;
            int cgpaAverage = 0;
            int cgpaGood = 0;
            int cgpaExcellent = 0;

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                active = Convert.ToInt32(new SqlCommand(
                    "SELECT COUNT(*) FROM STUDENT WHERE status='Active'", con)
                    .ExecuteScalar());

                inactive = Convert.ToInt32(new SqlCommand(
                    "SELECT COUNT(*) FROM STUDENT WHERE status <> 'Active' OR status IS NULL", con)
                    .ExecuteScalar());

                cgpaRisk = Convert.ToInt32(new SqlCommand(
                    "SELECT COUNT(*) FROM STUDENT WHERE cgpa < 2.00", con)
                    .ExecuteScalar());

                cgpaAverage = Convert.ToInt32(new SqlCommand(
                    "SELECT COUNT(*) FROM STUDENT WHERE cgpa >= 2.00 AND cgpa < 3.00", con)
                    .ExecuteScalar());

                cgpaGood = Convert.ToInt32(new SqlCommand(
                    "SELECT COUNT(*) FROM STUDENT WHERE cgpa >= 3.00 AND cgpa < 3.50", con)
                    .ExecuteScalar());

                cgpaExcellent = Convert.ToInt32(new SqlCommand(
                    "SELECT COUNT(*) FROM STUDENT WHERE cgpa >= 3.50", con)
                    .ExecuteScalar());
            }

            StringBuilder script = new StringBuilder();

            script.Append(@"
<script>
document.addEventListener('DOMContentLoaded', function () {

    new Chart(document.getElementById('statusChart'), {
        type: 'doughnut',
        data: {
            labels: ['Active', 'Inactive'],
            datasets: [{
                data: [");

            script.Append(active + "," + inactive);

            script.Append(@"]
            }]
        },
        options: {
            responsive: true,
            plugins: {
                legend: {
                    position: 'bottom'
                }
            }
        }
    });

    new Chart(document.getElementById('cgpaChart'), {
        type: 'bar',
        data: {
            labels: ['Below 2.00', '2.00 - 2.99', '3.00 - 3.49', '3.50+'],
            datasets: [{
                label: 'Number of Students',
                data: [");

            script.Append(cgpaRisk + "," + cgpaAverage + "," + cgpaGood + "," + cgpaExcellent);

            script.Append(@"]
            }]
        },
        options: {
            responsive: true,
            plugins: {
                legend: {
                    display: true
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        precision: 0
                    }
                }
            }
        }
    });

});
</script>");

            litChartScript.Text = script.ToString();
        }
    }
}