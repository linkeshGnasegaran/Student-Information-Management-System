using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Text;
using System.Text.RegularExpressions;

namespace Student_Information_Management_System.STUDENT
{
    public partial class AIAssistant : System.Web.UI.Page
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
                Session["AI_CHAT"] =
                    "<div class='msg bot-msg'>Hi, I am SIMS AI Assistant. Ask me about your CGPA, attendance, fees, courses, results, transcript, or academic risk.</div>";

                LoadChat();
            }
        }

        protected void btnAsk_Click(object sender, EventArgs e)
        {
            string question = txtQuestion.Text.Trim();

            if (string.IsNullOrWhiteSpace(question))
            {
                lblMessage.Text = "Please type a question.";
                lblMessage.CssClass = "d-block text-danger text-center fw-bold mt-3";
                return;
            }

            string answer = GetAIAnswer(question);

            Session["AI_CHAT"] +=
                "<div class='msg user-msg'>" + Server.HtmlEncode(question) + "</div>" +
                "<div class='msg bot-msg'>" + answer + "</div>";

            txtQuestion.Text = "";
            lblMessage.Text = "";

            LoadChat();
        }

        private void LoadChat()
        {
            litChat.Text = Session["AI_CHAT"] == null
                ? ""
                : Session["AI_CHAT"].ToString();
        }

        private string GetAIAnswer(string question)
        {
            string q = question.ToLower();

            if (Has(q, "cgpa", "gpa", "grade point"))
                return GetCGPAAnswer();

            if (Has(q, "attendance", "present", "absent", "class attendance"))
                return GetAttendanceAnswer();

            if (Has(q, "fee", "fees", "balance", "payment", "outstanding", "receipt"))
                return GetFeeAnswer();

            if (Has(q, "course", "subject", "registered", "enrolled", "taking"))
                return GetCourseAnswer();

            if (Has(q, "credit", "credits", "credit hour", "credit hours"))
                return GetCreditAnswer();

            if (Has(q, "risk", "academic risk", "warning", "danger", "fail"))
                return GetRiskAnswer();

            if (Has(q, "result", "results", "marks", "grade", "exam"))
                return GetResultAnswer();

            if (Has(q, "transcript", "print transcript", "academic transcript"))
                return "You can view and print your transcript by going to <b>Transcript</b> in the Student sidebar. The transcript uses your published results only.";

            if (Has(q, "register course", "course registration", "add course", "drop course"))
                return "Go to <b>Course Registration</b>. You can register only courses from your programme and current semester. The system checks duplicate registration, credit limit, available seats and HOP approval.";

            if (Has(q, "password", "change password", "reset password"))
                return "You can change your password from <b>My Profile</b>. Use a strong password with uppercase, lowercase, number and special character.";

            if (Has(q, "announcement", "announcements", "news", "notice"))
                return "University announcements are available under the <b>Announcements</b> page. You may also receive important alerts in Notifications.";

            if (Has(q, "message", "chat", "lecturer", "hop"))
                return "Use the <b>Messages</b> page to communicate with students, lecturers and HOP using the SIMS messaging system.";

            if (Has(q, "hello", "hi", "hey"))
                return "Hello. I can help you with CGPA, attendance, course registration, fees, results, transcript, academic risk, and university guidance.";

            if (Has(q, "thank", "thanks"))
                return "You're welcome. Keep checking your academic progress regularly.";

            return GetFallbackAnswer();
        }

        private bool Has(string text, params string[] words)
        {
            foreach (string word in words)
            {
                if (text.Contains(word))
                    return true;
            }

            return false;
        }

        private string GetCGPAAnswer()
        {
            decimal cgpa = GetDecimal(@"
                SELECT ISNULL(cgpa,0)
                FROM STUDENT
                WHERE student_id=@student_id");

            string standing;

            if (cgpa >= 3.50m)
                standing = "Dean List level.";
            else if (cgpa >= 2.00m)
                standing = "Good standing.";
            else if (cgpa > 0)
                standing = "Academic warning level. Please meet your lecturer or HOP.";
            else
                standing = "No CGPA available yet.";

            return "Your current CGPA is <b>" + cgpa.ToString("0.00") + "</b>. " + standing;
        }

        private string GetAttendanceAnswer()
        {
            decimal attendance = GetDecimal(@"
                SELECT ISNULL(
                    CAST(
                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END)
                        * 100.0 / NULLIF(COUNT(*),0)
                    AS DECIMAL(5,2)),0)
                FROM ATTENDANCE a
                INNER JOIN ENROLMENT e
                    ON a.enrolment_id=e.enrolment_id
                WHERE e.student_id=@student_id");

            if (attendance == 0)
                return "No attendance records are available yet.";

            if (attendance < 75)
                return "Your attendance is <b>" + attendance.ToString("0.00") + "%</b>. This is below the 75% threshold. Please improve attendance immediately.";

            return "Your attendance is <b>" + attendance.ToString("0.00") + "%</b>. Your attendance standing is good.";
        }

        private string GetFeeAnswer()
        {
            decimal balance = GetDecimal(@"
                SELECT ISNULL(SUM(balance_amount),0)
                FROM FEE
                WHERE student_id=@student_id");

            if (balance <= 0)
                return "You currently have no outstanding fee balance.";

            return "Your outstanding fee balance is <b>RM " + balance.ToString("0.00") + "</b>. You can view details and print receipts in <b>Fee Statement</b>.";
        }

        private string GetCourseAnswer()
        {
            int count = GetInt(@"
                SELECT COUNT(*)
                FROM ENROLMENT
                WHERE student_id=@student_id
                AND status IN ('Pending','Approved')");

            if (count == 0)
                return "You are not currently registered for any courses. Go to <b>Course Registration</b> to register available subjects.";

            return "You currently have <b>" + count + "</b> course registration records including pending and approved courses.";
        }

        private string GetCreditAnswer()
        {
            int earned = GetInt(@"
                SELECT ISNULL(SUM(c.credit_hours),0)
                FROM COURSE_MARKS cm
                INNER JOIN ENROLMENT e
                    ON cm.enrolment_id=e.enrolment_id
                INNER JOIN COURSE c
                    ON e.course_id=c.course_id
                WHERE e.student_id=@student_id
                AND cm.grade IS NOT NULL
                AND cm.grade <> 'F'");

            int current = GetInt(@"
                SELECT ISNULL(SUM(c.credit_hours),0)
                FROM ENROLMENT e
                INNER JOIN COURSE c
                    ON e.course_id=c.course_id
                WHERE e.student_id=@student_id
                AND e.status IN ('Pending','Approved')");

            return "You have earned <b>" + earned + "</b> credit hours and currently registered for <b>" + current + "</b> credit hours.";
        }

        private string GetRiskAnswer()
        {
            decimal cgpa = GetDecimal(@"
                SELECT ISNULL(cgpa,0)
                FROM STUDENT
                WHERE student_id=@student_id");

            decimal attendance = GetDecimal(@"
                SELECT ISNULL(
                    CAST(
                        SUM(CASE WHEN a.status='Present' THEN 1 ELSE 0 END)
                        * 100.0 / NULLIF(COUNT(*),0)
                    AS DECIMAL(5,2)),0)
                FROM ATTENDANCE a
                INNER JOIN ENROLMENT e
                    ON a.enrolment_id=e.enrolment_id
                WHERE e.student_id=@student_id");

            int failed = GetInt(@"
                SELECT COUNT(*)
                FROM COURSE_MARKS cm
                INNER JOIN ENROLMENT e
                    ON cm.enrolment_id=e.enrolment_id
                WHERE e.student_id=@student_id
                AND cm.grade='F'");

            int risk = 0;

            if (cgpa > 0 && cgpa < 2.00m) risk += 2;
            if (attendance > 0 && attendance < 75m) risk += 2;
            if (failed >= 2) risk += 2;
            else if (failed == 1) risk += 1;

            if (risk >= 4)
                return "Your academic risk level is <b>HIGH</b>. CGPA: " + cgpa.ToString("0.00") + ", Attendance: " + attendance.ToString("0.00") + "%, Failed Subjects: " + failed + ". Please meet your advisor urgently.";

            if (risk >= 2)
                return "Your academic risk level is <b>MEDIUM</b>. Monitor your attendance, failed subjects and CGPA closely.";

            return "Your academic risk level is <b>LOW</b>. Keep maintaining your academic performance.";
        }

        private string GetResultAnswer()
        {
            int resultCount = GetInt(@"
                SELECT COUNT(*)
                FROM COURSE_MARKS cm
                INNER JOIN ENROLMENT e
                    ON cm.enrolment_id=e.enrolment_id
                WHERE e.student_id=@student_id
                AND cm.grade IS NOT NULL");

            if (resultCount == 0)
                return "No published results are available yet.";

            return "You have <b>" + resultCount + "</b> published result records. Go to <b>My Results</b> to view marks, grade points, GPA and CGPA breakdown.";
        }

        private string GetFallbackAnswer()
        {
            return "I am designed for SIMS academic support. I can help with your CGPA, attendance, course registration, fees, payment receipts, results, transcript, notifications, messages and academic risk status. For questions outside official SIMS data, please contact HOP or the Academic Office for confirmation.";
        }

        private decimal GetDecimal(string query)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(query, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();

                object result = cmd.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                    return 0;

                return Convert.ToDecimal(result);
            }
        }

        private int GetInt(string query)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(query, con);
                cmd.Parameters.AddWithValue("@student_id", StudentID);

                con.Open();

                object result = cmd.ExecuteScalar();

                if (result == null || result == DBNull.Value)
                    return 0;

                return Convert.ToInt32(result);
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("LoginPage.aspx");
        }
    }
}