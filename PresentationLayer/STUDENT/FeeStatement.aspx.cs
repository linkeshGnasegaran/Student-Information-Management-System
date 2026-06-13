using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.STUDENT
{
    public partial class FeeStatement : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

        private int StudentID
        {
            get
            {
                return Session["StudentID"] == null
                    ? 0
                    : Convert.ToInt32(Session["StudentID"]);
            }
        }

        private int UserID
        {
            get
            {
                return Session["UserID"] == null
                    ? 0
                    : Convert.ToInt32(Session["UserID"]);
            }
        }

        private class AcademicPeriod
        {
            public int CalendarID { get; set; }
            public string AcademicYear { get; set; }
            public string Semester { get; set; }
        }

        private class PaymentTarget
        {
            public int EnrolmentFeeID { get; set; }
            public decimal TotalAmount { get; set; }
            public decimal PaidAmount { get; set; }
            public decimal BalanceAmount { get; set; }
            public decimal MinimumInstalmentAmount { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"] == null ||
                Session["Role"].ToString() != "STUDENT" ||
                StudentID <= 0 ||
                UserID <= 0)
            {
                Response.Redirect("LoginPage.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                LoadFilters();
                LoadPageData();
            }
        }

        // =====================================================
        // ACADEMIC PERIOD FILTERS
        // =====================================================

        private void LoadFilters()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlDataAdapter daYear = new SqlDataAdapter(@"
                    SELECT DISTINCT academic_year
                    FROM ACADEMIC_CALENDAR
                    WHERE academic_year IS NOT NULL
                    ORDER BY academic_year DESC", con);

                DataTable dtYear = new DataTable();
                daYear.Fill(dtYear);

                ddlAcademicYear.DataSource = dtYear;
                ddlAcademicYear.DataTextField = "academic_year";
                ddlAcademicYear.DataValueField = "academic_year";
                ddlAcademicYear.DataBind();
                ddlAcademicYear.Items.Insert(0, new ListItem("-- Select Academic Year --", ""));

                AcademicPeriod activePeriod = GetActiveAcademicPeriod();

                if (activePeriod != null)
                {
                    ListItem activeYear =
                        ddlAcademicYear.Items.FindByValue(activePeriod.AcademicYear);

                    if (activeYear != null)
                    {
                        ddlAcademicYear.ClearSelection();
                        activeYear.Selected = true;
                        LoadSemesterFilter(activePeriod.AcademicYear);

                        ListItem activeSemester =
                            ddlSemester.Items.FindByValue(activePeriod.Semester);

                        if (activeSemester != null)
                        {
                            ddlSemester.ClearSelection();
                            activeSemester.Selected = true;
                        }

                        return;
                    }
                }

                LoadSemesterFilter("");
            }
        }

        private void LoadSemesterFilter(string academicYear)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlDataAdapter daSemester = new SqlDataAdapter(@"
                    SELECT DISTINCT semester
                    FROM ACADEMIC_CALENDAR
                    WHERE (@academic_year = '' OR academic_year = @academic_year)
                    AND semester IS NOT NULL
                    ORDER BY semester", con);

                daSemester.SelectCommand.Parameters.AddWithValue(
                    "@academic_year",
                    academicYear ?? ""
                );

                DataTable dtSemester = new DataTable();
                daSemester.Fill(dtSemester);

                ddlSemester.DataSource = dtSemester;
                ddlSemester.DataTextField = "semester";
                ddlSemester.DataValueField = "semester";
                ddlSemester.DataBind();
                ddlSemester.Items.Insert(0, new ListItem("-- Select Semester --", ""));
            }
        }

        private AcademicPeriod GetActiveAcademicPeriod()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT TOP 1
                        calendar_id,
                        academic_year,
                        semester
                    FROM ACADEMIC_CALENDAR
                    WHERE status = 'Active'
                    ORDER BY start_date DESC, calendar_id DESC", con);

                con.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (dr.Read())
                    {
                        return new AcademicPeriod
                        {
                            CalendarID = Convert.ToInt32(dr["calendar_id"]),
                            AcademicYear = dr["academic_year"].ToString(),
                            Semester = dr["semester"].ToString()
                        };
                    }
                }
            }

            return null;
        }

        private int GetSelectedCalendarID()
        {
            if (string.IsNullOrWhiteSpace(ddlAcademicYear.SelectedValue) ||
                string.IsNullOrWhiteSpace(ddlSemester.SelectedValue))
            {
                return 0;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT TOP 1 calendar_id
                    FROM ACADEMIC_CALENDAR
                    WHERE academic_year = @academic_year
                    AND semester = @semester
                    ORDER BY calendar_id DESC", con);

                cmd.Parameters.AddWithValue(
                    "@academic_year",
                    ddlAcademicYear.SelectedValue
                );

                cmd.Parameters.AddWithValue(
                    "@semester",
                    ddlSemester.SelectedValue
                );

                con.Open();

                object value = cmd.ExecuteScalar();

                return value == null || value == DBNull.Value
                    ? 0
                    : Convert.ToInt32(value);
            }
        }

        protected void ddlAcademicYear_SelectedIndexChanged(object sender, EventArgs e)
        {
            pnlReceipt.Visible = false;

            LoadSemesterFilter(ddlAcademicYear.SelectedValue);
            LoadPageData();
        }

        protected void ddlSemester_SelectedIndexChanged(object sender, EventArgs e)
        {
            pnlReceipt.Visible = false;
            LoadPageData();
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            pnlReceipt.Visible = false;
            LoadPageData();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            pnlReceipt.Visible = false;
            LoadFilters();
            LoadPageData();
            ShowSuccess("Academic period reset to the active calendar.");
        }

        // =====================================================
        // MAIN LOAD METHODS
        // =====================================================

        private void LoadPageData()
        {
            ClearMessage();

            int calendarID = GetSelectedCalendarID();

            if (calendarID > 0)
            {
                SynchronizeCourseFees(calendarID);
            }

            LoadFeeSummary();
            LoadCourseFees();
            LoadPaymentHistory();
        }

        private void SynchronizeCourseFees(int calendarID)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(
                    "dbo.sp_GenerateEnrolmentFeesForStudent",
                    con
                );

                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@student_id", StudentID);
                cmd.Parameters.AddWithValue("@calendar_id", calendarID);

                con.Open();
                cmd.ExecuteNonQuery();

                SqlCommand refresh = new SqlCommand(
                    "dbo.sp_RefreshFeeStatement",
                    con
                );

                refresh.CommandType = CommandType.StoredProcedure;
                refresh.Parameters.AddWithValue("@student_id", StudentID);
                refresh.Parameters.AddWithValue("@calendar_id", calendarID);

                refresh.ExecuteNonQuery();
            }
        }

        private void LoadFeeSummary()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT
                        COUNT(e.enrolment_id) AS ApprovedCourseCount,
                        ISNULL(SUM(CASE
                            WHEN ef.enrolment_fee_id IS NULL THEN 1
                            ELSE 0
                        END), 0) AS FeeNotGeneratedCount,
                        ISNULL(SUM(ef.total_amount), 0.00) AS TotalFee,
                        ISNULL(SUM(ef.paid_amount), 0.00) AS PaidFee,
                        ISNULL(SUM(ef.balance_amount), 0.00) AS BalanceFee
                    FROM ENROLMENT e
                    INNER JOIN ACADEMIC_CALENDAR ac
                        ON e.calendar_id = ac.calendar_id
                    LEFT JOIN ENROLMENT_FEE ef
                        ON e.enrolment_id = ef.enrolment_id
                    WHERE e.student_id = @student_id
                    AND e.status = 'Approved'
                    AND (@academic_year = '' OR ac.academic_year = @academic_year)
                    AND (@semester = '' OR ac.semester = @semester)", con);

                cmd.Parameters.AddWithValue("@student_id", StudentID);
                cmd.Parameters.AddWithValue("@academic_year", ddlAcademicYear.SelectedValue);
                cmd.Parameters.AddWithValue("@semester", ddlSemester.SelectedValue);

                con.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (!dr.Read())
                    {
                        SetSummaryValues(0, 0, 0);
                        lblFeeStatus.Text = "No Course Fees";
                        lblFeeStatus.CssClass = "text-muted fw-bold";
                        return;
                    }

                    int approvedCourses =
                        Convert.ToInt32(dr["ApprovedCourseCount"]);

                    int feeNotGenerated =
                        Convert.ToInt32(dr["FeeNotGeneratedCount"]);

                    decimal total =
                        Convert.ToDecimal(dr["TotalFee"]);

                    decimal paid =
                        Convert.ToDecimal(dr["PaidFee"]);

                    decimal balance =
                        Convert.ToDecimal(dr["BalanceFee"]);

                    SetSummaryValues(total, paid, balance);

                    if (approvedCourses == 0)
                    {
                        lblFeeStatus.Text = "No Approved Courses";
                        lblFeeStatus.CssClass = "text-muted fw-bold";
                    }
                    else if (feeNotGenerated > 0)
                    {
                        lblFeeStatus.Text = "Fee Setup Pending";
                        lblFeeStatus.CssClass = "text-warning fw-bold";
                    }
                    else if (total > 0 && balance <= 0)
                    {
                        lblFeeStatus.Text = "Paid";
                        lblFeeStatus.CssClass = "text-success fw-bold";
                    }
                    else if (paid > 0)
                    {
                        lblFeeStatus.Text = "Partial";
                        lblFeeStatus.CssClass = "text-warning fw-bold";
                    }
                    else
                    {
                        lblFeeStatus.Text = "Unpaid";
                        lblFeeStatus.CssClass = "text-danger fw-bold";
                    }
                }
            }
        }

        private void SetSummaryValues(
            decimal total,
            decimal paid,
            decimal balance)
        {
            lblTotalFee.Text = total.ToString("0.00");
            lblPaidAmount.Text = paid.ToString("0.00");
            lblBalance.Text = balance.ToString("0.00");

            decimal progress = total <= 0
                ? 0
                : (paid / total) * 100;

            if (progress > 100)
            {
                progress = 100;
            }

            lblPaymentProgress.Text = progress.ToString("0");
            pnlPaymentProgress.Style["width"] =
                progress.ToString("0") + "%";
        }

        private void LoadCourseFees()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlDataAdapter da = new SqlDataAdapter(@"
                    SELECT
                        ISNULL(ef.enrolment_fee_id, 0) AS enrolment_fee_id,
                        c.course_code,
                        c.course_name,
                        c.credit_hours,
                        ISNULL(ef.total_amount, 0.00) AS total_amount,
                        ISNULL(ef.paid_amount, 0.00) AS paid_amount,
                        ISNULL(ef.balance_amount, 0.00) AS balance_amount,
                        ef.due_date,
                        CASE
                            WHEN ef.enrolment_fee_id IS NULL
                                THEN 'Fee Not Generated'
                            WHEN ef.balance_amount <= 0.00
                                THEN 'Paid'
                            WHEN ef.paid_amount > 0.00
                                THEN 'Partial'
                            ELSE 'Unpaid'
                        END AS payment_status,
                        CASE
                            WHEN ef.enrolment_fee_id IS NOT NULL
                            AND ef.balance_amount > 0.00
                                THEN CAST(1 AS BIT)
                            ELSE CAST(0 AS BIT)
                        END AS can_pay
                    FROM ENROLMENT e
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    INNER JOIN ACADEMIC_CALENDAR ac
                        ON e.calendar_id = ac.calendar_id
                    LEFT JOIN ENROLMENT_FEE ef
                        ON e.enrolment_id = ef.enrolment_id
                    WHERE e.student_id = @student_id
                    AND e.status = 'Approved'
                    AND (@academic_year = '' OR ac.academic_year = @academic_year)
                    AND (@semester = '' OR ac.semester = @semester)
                    ORDER BY ac.academic_year DESC,
                             ac.semester DESC,
                             c.course_code", con);

                da.SelectCommand.Parameters.AddWithValue(
                    "@student_id",
                    StudentID
                );

                da.SelectCommand.Parameters.AddWithValue(
                    "@academic_year",
                    ddlAcademicYear.SelectedValue
                );

                da.SelectCommand.Parameters.AddWithValue(
                    "@semester",
                    ddlSemester.SelectedValue
                );

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvCourseFees.DataSource = dt;
                gvCourseFees.DataBind();
            }
        }

        private void LoadPaymentHistory()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlDataAdapter da = new SqlDataAdapter(@"
                    SELECT
                        p.payment_id,
                        f.academic_year,
                        f.semester,
                        p.payment_date,
                        p.amount_paid,
                        p.payment_method,
                        p.payment_reference,
                        p.receipt_no,
                        p.status
                    FROM PAYMENT p
                    INNER JOIN FEE f
                        ON p.fee_id = f.fee_id
                    WHERE f.student_id = @student_id
                    AND (@academic_year = '' OR f.academic_year = @academic_year)
                    AND (@semester = '' OR f.semester = @semester)
                    ORDER BY p.payment_date DESC,
                             p.payment_id DESC", con);

                da.SelectCommand.Parameters.AddWithValue(
                    "@student_id",
                    StudentID
                );

                da.SelectCommand.Parameters.AddWithValue(
                    "@academic_year",
                    ddlAcademicYear.SelectedValue
                );

                da.SelectCommand.Parameters.AddWithValue(
                    "@semester",
                    ddlSemester.SelectedValue
                );

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvPayments.DataSource = dt;
                gvPayments.DataBind();
            }
        }

        // =====================================================
        // PAYMENT
        // =====================================================

        protected void btnMakePayment_Click(object sender, EventArgs e)
        {
            pnlReceipt.Visible = false;
            ClearMessage();

            int calendarID = GetSelectedCalendarID();

            if (calendarID <= 0)
            {
                ShowError(
                    "Please select one academic year and semester before making a payment."
                );
                return;
            }

            List<int> selectedFeeIDs = GetSelectedEnrolmentFeeIDs();

            if (selectedFeeIDs.Count == 0)
            {
                ShowError(
                    "Select at least one unpaid course enrolment fee."
                );
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    List<PaymentTarget> targets =
                        GetPaymentTargets(
                            con,
                            tx,
                            selectedFeeIDs,
                            calendarID
                        );

                    if (targets.Count != selectedFeeIDs.Count)
                    {
                        throw new Exception(
                            "One or more selected course fees are no longer available for payment. Refresh the page and try again."
                        );
                    }

                    decimal selectedBalance = 0;
                    decimal minimumInstalment = 0;

                    foreach (PaymentTarget target in targets)
                    {
                        selectedBalance += target.BalanceAmount;
                        minimumInstalment +=
                            target.MinimumInstalmentAmount;
                    }

                    if (selectedBalance <= 0)
                    {
                        throw new Exception(
                            "The selected course fees are already fully paid."
                        );
                    }

                    decimal paymentAmount;

                    if (rblPaymentPlan.SelectedValue == "Full")
                    {
                        paymentAmount = selectedBalance;
                    }
                    else
                    {
                        if (!decimal.TryParse(
                            txtAmountPay.Text.Trim(),
                            NumberStyles.Number,
                            CultureInfo.InvariantCulture,
                            out paymentAmount))
                        {
                            throw new Exception(
                                "Enter a valid monthly or instalment payment amount."
                            );
                        }

                        if (paymentAmount <= 0)
                        {
                            throw new Exception(
                                "Payment amount must be greater than zero."
                            );
                        }

                        if (paymentAmount < minimumInstalment)
                        {
                            throw new Exception(
                                "The selected course fees require a minimum instalment payment of RM " +
                                minimumInstalment.ToString("0.00") + "."
                            );
                        }
                    }

                    if (paymentAmount > selectedBalance)
                    {
                        throw new Exception(
                            "Payment amount cannot exceed the outstanding balance of the selected courses."
                        );
                    }

                    int feeID = EnsureFeeHeader(
                        con,
                        tx,
                        calendarID
                    );

                    string receiptNo = GenerateReceiptNumber();
                    string paymentReference =
                        GeneratePaymentReference();

                    SqlCommand insertPayment = new SqlCommand(@"
                        INSERT INTO PAYMENT
                        (
                            fee_id,
                            payment_date,
                            amount_paid,
                            payment_method,
                            receipt_no,
                            payment_reference,
                            status,
                            remarks,
                            created_at,
                            receipt_generated_at
                        )
                        VALUES
                        (
                            @fee_id,
                            GETDATE(),
                            @amount_paid,
                            @payment_method,
                            @receipt_no,
                            @payment_reference,
                            'Successful',
                            @remarks,
                            GETDATE(),
                            GETDATE()
                        );

                        SELECT SCOPE_IDENTITY();", con, tx);

                    insertPayment.Parameters.AddWithValue(
                        "@fee_id",
                        feeID
                    );

                    insertPayment.Parameters.AddWithValue(
                        "@amount_paid",
                        paymentAmount
                    );

                    insertPayment.Parameters.AddWithValue(
                        "@payment_method",
                        ddlPaymentMethod.SelectedValue
                    );

                    insertPayment.Parameters.AddWithValue(
                        "@receipt_no",
                        receiptNo
                    );

                    insertPayment.Parameters.AddWithValue(
                        "@payment_reference",
                        paymentReference
                    );

                    insertPayment.Parameters.AddWithValue(
                        "@remarks",
                        rblPaymentPlan.SelectedValue == "Full"
                            ? "Full payment for selected course enrolment fees."
                            : "Monthly / instalment payment for selected course enrolment fees."
                    );

                    int paymentID =
                        Convert.ToInt32(
                            Convert.ToDecimal(
                                insertPayment.ExecuteScalar()
                            )
                        );

                    decimal remainingAmount = paymentAmount;

                    foreach (PaymentTarget target in targets)
                    {
                        if (remainingAmount <= 0)
                        {
                            break;
                        }

                        decimal allocatedAmount =
                            remainingAmount > target.BalanceAmount
                                ? target.BalanceAmount
                                : remainingAmount;

                        InsertPaymentAllocation(
                            con,
                            tx,
                            paymentID,
                            target.EnrolmentFeeID,
                            allocatedAmount
                        );

                        UpdateEnrolmentFeeBalance(
                            con,
                            tx,
                            target,
                            allocatedAmount
                        );

                        remainingAmount -= allocatedAmount;
                    }

                    RefreshFeeStatement(
                        con,
                        tx,
                        calendarID
                    );

                    InsertPaymentNotification(
                        con,
                        tx,
                        receiptNo,
                        paymentAmount
                    );

                    InsertTransactionLog(
                        con,
                        tx,
                        paymentID,
                        receiptNo,
                        paymentAmount
                    );

                    tx.Commit();

                    txtAmountPay.Text = "";

                    LoadPageData();
                    LoadReceipt(paymentID);

                    ShowSuccess(
                        "Payment recorded successfully. Official receipt " +
                        receiptNo + " has been generated and saved."
                    );
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError("Payment could not be completed: " + ex.Message);
                }
            }
        }

        private List<int> GetSelectedEnrolmentFeeIDs()
        {
            List<int> ids = new List<int>();

            foreach (GridViewRow row in gvCourseFees.Rows)
            {
                CheckBox chkPay =
                    row.FindControl("chkPay") as CheckBox;

                if (chkPay != null && chkPay.Visible && chkPay.Checked)
                {
                    int enrolmentFeeID =
                        Convert.ToInt32(
                            gvCourseFees.DataKeys[row.RowIndex].Value
                        );

                    if (enrolmentFeeID > 0)
                    {
                        ids.Add(enrolmentFeeID);
                    }
                }
            }

            return ids;
        }

        private List<PaymentTarget> GetPaymentTargets(
            SqlConnection con,
            SqlTransaction tx,
            List<int> enrolmentFeeIDs,
            int calendarID)
        {
            List<PaymentTarget> targets =
                new List<PaymentTarget>();

            List<string> parameterNames =
                new List<string>();

            for (int i = 0; i < enrolmentFeeIDs.Count; i++)
            {
                parameterNames.Add("@fee_id_" + i);
            }

            string query = @"
                SELECT
                    ef.enrolment_fee_id,
                    ef.total_amount,
                    ef.paid_amount,
                    ef.balance_amount,
                    cf.minimum_instalment_amount
                FROM ENROLMENT_FEE ef WITH (UPDLOCK, ROWLOCK)
                INNER JOIN ENROLMENT e
                    ON ef.enrolment_id = e.enrolment_id
                INNER JOIN COURSE_FEE cf
                    ON ef.course_fee_id = cf.course_fee_id
                WHERE e.student_id = @student_id
                AND e.calendar_id = @calendar_id
                AND ef.balance_amount > 0
                AND ef.enrolment_fee_id IN (" +
                string.Join(",", parameterNames.ToArray()) + @")
                ORDER BY ef.enrolment_fee_id";

            SqlCommand cmd = new SqlCommand(query, con, tx);

            cmd.Parameters.AddWithValue("@student_id", StudentID);
            cmd.Parameters.AddWithValue("@calendar_id", calendarID);

            for (int i = 0; i < enrolmentFeeIDs.Count; i++)
            {
                cmd.Parameters.AddWithValue(
                    parameterNames[i],
                    enrolmentFeeIDs[i]
                );
            }

            using (SqlDataReader dr = cmd.ExecuteReader())
            {
                while (dr.Read())
                {
                    targets.Add(
                        new PaymentTarget
                        {
                            EnrolmentFeeID =
                                Convert.ToInt32(
                                    dr["enrolment_fee_id"]
                                ),
                            TotalAmount =
                                Convert.ToDecimal(
                                    dr["total_amount"]
                                ),
                            PaidAmount =
                                Convert.ToDecimal(
                                    dr["paid_amount"]
                                ),
                            BalanceAmount =
                                Convert.ToDecimal(
                                    dr["balance_amount"]
                                ),
                            MinimumInstalmentAmount =
                                Convert.ToDecimal(
                                    dr["minimum_instalment_amount"]
                                )
                        }
                    );
                }
            }

            return targets;
        }

        private int EnsureFeeHeader(
            SqlConnection con,
            SqlTransaction tx,
            int calendarID)
        {
            SqlCommand calendarCmd = new SqlCommand(@"
                SELECT academic_year, semester
                FROM ACADEMIC_CALENDAR
                WHERE calendar_id = @calendar_id", con, tx);

            calendarCmd.Parameters.AddWithValue(
                "@calendar_id",
                calendarID
            );

            string academicYear;
            string semester;

            using (SqlDataReader dr = calendarCmd.ExecuteReader())
            {
                if (!dr.Read())
                {
                    throw new Exception(
                        "Academic calendar record was not found."
                    );
                }

                academicYear = dr["academic_year"].ToString();
                semester = dr["semester"].ToString();
            }

            SqlCommand existingCmd = new SqlCommand(@"
                SELECT TOP 1 fee_id
                FROM FEE WITH (UPDLOCK, HOLDLOCK)
                WHERE student_id = @student_id
                AND academic_year = @academic_year
                AND semester = @semester
                ORDER BY fee_id DESC", con, tx);

            existingCmd.Parameters.AddWithValue(
                "@student_id",
                StudentID
            );

            existingCmd.Parameters.AddWithValue(
                "@academic_year",
                academicYear
            );

            existingCmd.Parameters.AddWithValue(
                "@semester",
                semester
            );

            object existing = existingCmd.ExecuteScalar();

            if (existing != null && existing != DBNull.Value)
            {
                return Convert.ToInt32(existing);
            }

            SqlCommand insertCmd = new SqlCommand(@"
                INSERT INTO FEE
                (
                    student_id,
                    calendar_id,
                    academic_year,
                    semester,
                    total_amount,
                    paid_amount,
                    balance_amount,
                    status
                )
                VALUES
                (
                    @student_id,
                    @calendar_id,
                    @academic_year,
                    @semester,
                    0.00,
                    0.00,
                    0.00,
                    'Unpaid'
                );

                SELECT SCOPE_IDENTITY();", con, tx);

            insertCmd.Parameters.AddWithValue(
                "@student_id",
                StudentID
            );

            insertCmd.Parameters.AddWithValue(
                "@calendar_id",
                calendarID
            );

            insertCmd.Parameters.AddWithValue(
                "@academic_year",
                academicYear
            );

            insertCmd.Parameters.AddWithValue(
                "@semester",
                semester
            );

            return Convert.ToInt32(
                Convert.ToDecimal(
                    insertCmd.ExecuteScalar()
                )
            );
        }

        private void InsertPaymentAllocation(
            SqlConnection con,
            SqlTransaction tx,
            int paymentID,
            int enrolmentFeeID,
            decimal allocatedAmount)
        {
            SqlCommand cmd = new SqlCommand(@"
                INSERT INTO PAYMENT_ALLOCATION
                (
                    payment_id,
                    enrolment_fee_id,
                    allocated_amount,
                    created_at
                )
                VALUES
                (
                    @payment_id,
                    @enrolment_fee_id,
                    @allocated_amount,
                    GETDATE()
                )", con, tx);

            cmd.Parameters.AddWithValue("@payment_id", paymentID);
            cmd.Parameters.AddWithValue(
                "@enrolment_fee_id",
                enrolmentFeeID
            );

            cmd.Parameters.AddWithValue(
                "@allocated_amount",
                allocatedAmount
            );

            cmd.ExecuteNonQuery();
        }

        private void UpdateEnrolmentFeeBalance(
            SqlConnection con,
            SqlTransaction tx,
            PaymentTarget target,
            decimal allocatedAmount)
        {
            decimal newPaidAmount =
                target.PaidAmount + allocatedAmount;

            decimal newBalanceAmount =
                target.TotalAmount - newPaidAmount;

            if (newBalanceAmount < 0)
            {
                newBalanceAmount = 0;
            }

            string status = newBalanceAmount <= 0
                ? "Paid"
                : "Partial";

            SqlCommand cmd = new SqlCommand(@"
                UPDATE ENROLMENT_FEE
                SET paid_amount = @paid_amount,
                    balance_amount = @balance_amount,
                    status = @status,
                    updated_at = GETDATE()
                WHERE enrolment_fee_id = @enrolment_fee_id", con, tx);

            cmd.Parameters.AddWithValue(
                "@paid_amount",
                newPaidAmount
            );

            cmd.Parameters.AddWithValue(
                "@balance_amount",
                newBalanceAmount
            );

            cmd.Parameters.AddWithValue("@status", status);
            cmd.Parameters.AddWithValue(
                "@enrolment_fee_id",
                target.EnrolmentFeeID
            );

            cmd.ExecuteNonQuery();
        }

        private void RefreshFeeStatement(
            SqlConnection con,
            SqlTransaction tx,
            int calendarID)
        {
            SqlCommand cmd = new SqlCommand(
                "dbo.sp_RefreshFeeStatement",
                con,
                tx
            );

            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@student_id", StudentID);
            cmd.Parameters.AddWithValue("@calendar_id", calendarID);

            cmd.ExecuteNonQuery();
        }

        private void InsertPaymentNotification(
            SqlConnection con,
            SqlTransaction tx,
            string receiptNo,
            decimal paymentAmount)
        {
            SqlCommand cmd = new SqlCommand(@"
                INSERT INTO NOTIFICATION
                (
                    user_id,
                    type,
                    message,
                    is_read,
                    created_at
                )
                VALUES
                (
                    @user_id,
                    'Payment Receipt',
                    @message,
                    0,
                    GETDATE()
                )", con, tx);

            cmd.Parameters.AddWithValue("@user_id", UserID);
            cmd.Parameters.AddWithValue(
                "@message",
                "Payment successful. Receipt No: " +
                receiptNo +
                ". Amount paid: RM " +
                paymentAmount.ToString("0.00") + "."
            );

            cmd.ExecuteNonQuery();
        }

        private void InsertTransactionLog(
            SqlConnection con,
            SqlTransaction tx,
            int paymentID,
            string receiptNo,
            decimal paymentAmount)
        {
            SqlCommand cmd = new SqlCommand(@"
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
                    'PAYMENT_RECORDED',
                    'PAYMENT',
                    @payment_id,
                    @description,
                    GETDATE()
                )", con, tx);

            cmd.Parameters.AddWithValue("@user_id", UserID);
            cmd.Parameters.AddWithValue(
                "@payment_id",
                paymentID
            );

            cmd.Parameters.AddWithValue(
                "@description",
                "Course payment recorded. Receipt: " +
                receiptNo +
                ". Amount: RM " +
                paymentAmount.ToString("0.00") + "."
            );

            cmd.ExecuteNonQuery();
        }

        private string GenerateReceiptNumber()
        {
            return "RCPT-" +
                DateTime.Now.ToString("yyyyMMdd") +
                "-" +
                Guid.NewGuid()
                    .ToString("N")
                    .Substring(0, 8)
                    .ToUpper();
        }

        private string GeneratePaymentReference()
        {
            return "PAY-" +
                DateTime.Now.ToString("yyyyMMddHHmmss") +
                "-" +
                Guid.NewGuid()
                    .ToString("N")
                    .Substring(0, 6)
                    .ToUpper();
        }

        // =====================================================
        // RECEIPTS
        // =====================================================

        protected void gvPayments_RowCommand(
            object sender,
            GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ViewReceipt")
            {
                int rowIndex =
                    Convert.ToInt32(e.CommandArgument);

                int paymentID =
                    Convert.ToInt32(
                        gvPayments.DataKeys[rowIndex].Value
                    );

                LoadReceipt(paymentID);
            }
        }

        private void LoadReceipt(int paymentID)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT
                        s.full_name,
                        s.matric_number,
                        f.academic_year,
                        f.semester,
                        p.receipt_no,
                        p.payment_reference,
                        p.payment_date,
                        p.payment_method,
                        p.status,
                        p.amount_paid
                    FROM PAYMENT p
                    INNER JOIN FEE f
                        ON p.fee_id = f.fee_id
                    INNER JOIN STUDENT s
                        ON f.student_id = s.student_id
                    WHERE p.payment_id = @payment_id
                    AND s.student_id = @student_id", con);

                cmd.Parameters.AddWithValue(
                    "@payment_id",
                    paymentID
                );

                cmd.Parameters.AddWithValue(
                    "@student_id",
                    StudentID
                );

                con.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (!dr.Read())
                    {
                        pnlReceipt.Visible = false;
                        ShowError("Receipt was not found.");
                        return;
                    }

                    lblReceiptStudentName.Text =
                        dr["full_name"].ToString();

                    lblReceiptMatric.Text =
                        dr["matric_number"].ToString();

                    lblReceiptYear.Text =
                        dr["academic_year"].ToString();

                    lblReceiptSemester.Text =
                        dr["semester"].ToString();

                    lblReceiptNo.Text =
                        dr["receipt_no"].ToString();

                    lblReceiptReference.Text =
                        dr["payment_reference"].ToString();

                    lblReceiptDate.Text =
                        Convert.ToDateTime(
                            dr["payment_date"]
                        ).ToString("yyyy-MM-dd HH:mm");

                    lblReceiptMethod.Text =
                        dr["payment_method"].ToString();

                    lblReceiptStatus.Text =
                        dr["status"].ToString();

                    lblReceiptAmount.Text =
                        Convert.ToDecimal(
                            dr["amount_paid"]
                        ).ToString("0.00");
                }

                SqlDataAdapter da = new SqlDataAdapter(@"
                    SELECT
                        c.course_code,
                        c.course_name,
                        ef.total_amount,
                        pa.allocated_amount
                    FROM PAYMENT_ALLOCATION pa
                    INNER JOIN ENROLMENT_FEE ef
                        ON pa.enrolment_fee_id = ef.enrolment_fee_id
                    INNER JOIN ENROLMENT e
                        ON ef.enrolment_id = e.enrolment_id
                    INNER JOIN COURSE c
                        ON e.course_id = c.course_id
                    WHERE pa.payment_id = @payment_id
                    ORDER BY c.course_code", con);

                da.SelectCommand.Parameters.AddWithValue(
                    "@payment_id",
                    paymentID
                );

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvReceiptItems.DataSource = dt;
                gvReceiptItems.DataBind();

                pnlReceipt.Visible = true;
            }
        }

        // =====================================================
        // NAVIGATION AND MESSAGES
        // =====================================================

        protected void btnDashboard_Click(object sender, EventArgs e)
        {
            Response.Redirect("StudentDashboard.aspx");
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("LoginPage.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void ClearMessage()
        {
            lblMessage.Text = "";
            lblMessage.CssClass =
                "d-block text-center fw-bold mb-3 no-print";
        }

        private void ShowError(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass =
                "d-block text-danger text-center fw-bold mb-3 no-print";
        }

        private void ShowSuccess(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass =
                "d-block text-success text-center fw-bold mb-3 no-print";
        }
    }
}
