<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="FeeStatement.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.FeeStatement" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Payment</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>

    <style>
        .receipt-box {
            background: #ffffff !important;
            color: #111827 !important;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            padding: 30px;
            margin-top: 20px;
            box-shadow: 0 18px 45px rgba(15,23,42,.08);
        }

        .receipt-box,
        .receipt-box * {
            color: #111827 !important;
            visibility: visible !important;
            opacity: 1 !important;
            text-shadow: none !important;
        }

        .receipt-title {
            text-align: center;
            background: #ffffff !important;
            border-bottom: 2px solid #111827 !important;
            padding-bottom: 12px;
            margin-bottom: 20px;
        }

        .payment-progress {
            height: 18px;
            border-radius: 999px;
            background: rgba(148,163,184,.25);
            overflow: hidden;
        }

        .payment-progress-fill {
            height: 100%;
            border-radius: 999px;
            background: linear-gradient(135deg, rgba(37,99,235,.9), rgba(34,211,238,.8));
        }

        .payment-plan-list label {
            margin-right: 20px;
            font-weight: 600;
        }

        .course-payment-note {
            font-size: 13px;
            color: #64748b;
        }

        .receipt-box .table,
        .receipt-box .table th,
        .receipt-box .table td {
            background: #ffffff !important;
            color: #111827 !important;
            border-color: #d1d5db !important;
        }

        body.dark-mode .receipt-box,
        body.dark-mode .receipt-box *,
        [data-theme="dark"] .receipt-box,
        [data-theme="dark"] .receipt-box * {
            color: #111827 !important;
            visibility: visible !important;
            opacity: 1 !important;
        }

        body.dark-mode .receipt-box,
        [data-theme="dark"] .receipt-box {
            background: #ffffff !important;
        }

        @media print {
            .no-print,
            .topbar,
            .sidebar,
            .hero-card,
            .glass-panel,
            .metric-card {
                display: none !important;
            }

            body,
            body.dark-mode,
            [data-theme="dark"] body {
                background: #ffffff !important;
            }

            .col-md-10,
            .container-fluid {
                width: 100% !important;
                max-width: 100% !important;
                flex: 0 0 100% !important;
                padding: 0 !important;
                margin: 0 !important;
            }

            .receipt-box {
                display: block !important;
                border: none !important;
                box-shadow: none !important;
                border-radius: 0 !important;
                padding: 20px !important;
            }
        }
    </style>

    <script>
        function PrintReceipt() {
            window.print();
        }
    </script>
</head>

<body>
<form id="form1" runat="server">

    <nav class="navbar topbar px-4 py-3 no-print">
        <span class="navbar-brand fw-bold text-dark">
            <span class="blue-dot"></span>SIMS Student Portal
        </span>

        <div class="d-flex gap-2">
            <asp:Button ID="btnDashboard" runat="server"
                Text="Dashboard"
                CssClass="btn btn-ios-light btn-sm"
                OnClick="btnDashboard_Click" />

            <asp:Button ID="btnLogout" runat="server"
                Text="Logout"
                CssClass="btn btn-ios-light btn-sm"
                OnClick="btnLogout_Click" />
        </div>
    </nav>

    <div class="container-fluid dashboard-shell">
        <div class="row">

            <div class="col-md-2 sidebar p-3 no-print">

                <div class="section-title">Student</div>

                <a href="StudentDashboard.aspx">
                    <i class="bi bi-grid-1x2-fill me-2"></i>Dashboard
                </a>

                <a href="MyProfile.aspx">
                    <i class="bi bi-person-circle me-2"></i>My Profile
                </a>

                <a href="CourseRegistration.aspx">
                    <i class="bi bi-journal-plus me-2"></i>Course Registration
                </a>

                <div class="section-title">Academic</div>

                <a href="MyAttendance.aspx">
                    <i class="bi bi-calendar2-check-fill me-2"></i>My Attendance
                </a>

                <a href="MyResults.aspx">
                    <i class="bi bi-award-fill me-2"></i>My Results
                </a>

                <a href="AcademicTranscript.aspx">
                    <i class="bi bi-file-earmark-text-fill me-2"></i>Transcript
                </a>

                <a href="PerformanceReport.aspx">
                    <i class="bi bi-graph-up-arrow me-2"></i>Performance
                </a>

                <div class="section-title">Services</div>

                <a href="FeeStatement.aspx" class="active">
                    <i class="bi bi-credit-card-fill me-2"></i>Payment
                </a>

                <a href="Notifications.aspx">
                    <i class="bi bi-bell-fill me-2"></i>Notifications
                </a>

                <a href="Messages.aspx">
                    <i class="bi bi-envelope-fill me-2"></i>Messages
                </a>

                <a href="Announcements.aspx">
                    <i class="bi bi-megaphone-fill me-2"></i>Announcements
                </a>

                <a href="AIAssistant.aspx">
                    <i class="bi bi-robot me-2"></i>AI Assistant
                </a>

            </div>

            <div class="col-md-10 p-4">

                <div class="glass-card hero-card mb-4 no-print">
                    <span class="pill">
                        <i class="bi bi-wallet2 me-1"></i>
                        Student Finance
                    </span>

                    <h2 class="fw-bold mt-3 mb-1">Course Payment</h2>

                    <p class="text-muted mb-0">
                        Pay approved course enrolment fees in full or by monthly instalment. Every confirmed payment is stored with an official receipt.
                    </p>
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="d-block text-center fw-bold mb-3 no-print" />

                <div class="row g-4 mb-4 no-print">

                    <div class="col-md-3">
                        <div class="glass-card metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-cash-stack"></i>
                            </div>

                            <div class="metric-title">Course Fees</div>

                            <div class="metric-value">
                                RM <asp:Label ID="lblTotalFee" runat="server" Text="0.00" />
                            </div>

                            <div class="metric-note">Approved enrolled course charges.</div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="glass-card metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-check-circle-fill"></i>
                            </div>

                            <div class="metric-title">Paid Amount</div>

                            <div class="metric-value">
                                RM <asp:Label ID="lblPaidAmount" runat="server" Text="0.00" />
                            </div>

                            <div class="metric-note">Payments confirmed and recorded.</div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="glass-card metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-exclamation-circle-fill"></i>
                            </div>

                            <div class="metric-title">Outstanding</div>

                            <div class="metric-value">
                                RM <asp:Label ID="lblBalance" runat="server" Text="0.00" />
                            </div>

                            <div class="metric-note">Balance across selected courses.</div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="glass-card metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-receipt-cutoff"></i>
                            </div>

                            <div class="metric-title">Payment Status</div>

                            <div class="metric-value" style="font-size:26px;">
                                <asp:Label ID="lblFeeStatus" runat="server" Text="-" />
                            </div>

                            <div class="metric-note">Paid / Partial / Unpaid.</div>
                        </div>
                    </div>

                </div>

                <div class="glass-card glass-panel p-4 mb-4 no-print">

                    <h5 class="fw-bold mb-3">
                        <i class="bi bi-filter-circle-fill me-2 text-primary"></i>
                        Academic Period
                    </h5>

                    <div class="row g-3">

                        <div class="col-md-4">
                            <label class="form-label">Academic Year</label>
                            <asp:DropDownList ID="ddlAcademicYear" runat="server"
                                CssClass="form-select"
                                AutoPostBack="true"
                                OnSelectedIndexChanged="ddlAcademicYear_SelectedIndexChanged">
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-4">
                            <label class="form-label">Semester</label>
                            <asp:DropDownList ID="ddlSemester" runat="server"
                                CssClass="form-select"
                                AutoPostBack="true"
                                OnSelectedIndexChanged="ddlSemester_SelectedIndexChanged">
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-2 d-flex align-items-end">
                            <asp:Button ID="btnSearch" runat="server"
                                Text="Search"
                                CssClass="btn btn-ios-primary w-100"
                                OnClick="btnSearch_Click" />
                        </div>

                        <div class="col-md-2 d-flex align-items-end">
                            <asp:Button ID="btnReset" runat="server"
                                Text="Reset"
                                CssClass="btn btn-ios-light w-100"
                                OnClick="btnReset_Click" />
                        </div>

                    </div>

                </div>

                <div class="glass-card glass-panel p-4 mb-4 no-print">

                    <h5 class="fw-bold mb-3">
                        <i class="bi bi-bar-chart-fill me-2 text-primary"></i>
                        Payment Progress
                    </h5>

                    <div class="d-flex justify-content-between fw-bold mb-2">
                        <span>Paid Progress</span>
                        <span><asp:Label ID="lblPaymentProgress" runat="server" Text="0" />%</span>
                    </div>

                    <div class="payment-progress">
                        <asp:Panel ID="pnlPaymentProgress" runat="server"
                            CssClass="payment-progress-fill"
                            Style="width:0%;">
                        </asp:Panel>
                    </div>

                </div>

                <div class="glass-card glass-panel p-4 mb-4 no-print">

                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-journal-check me-2 text-primary"></i>
                        Course Enrolment Fee Status
                    </h5>

                    <p class="course-payment-note mb-3">
                        Select one or more unpaid courses below. “Unpaid” means the course enrolment fee has not been paid yet. “Fee Not Generated” means Finance/HOP has not configured a course fee for that course and academic period.
                    </p>

                    <div class="table-responsive">
                        <asp:GridView ID="gvCourseFees" runat="server"
                            CssClass="table table-bordered table-hover"
                            AutoGenerateColumns="False"
                            GridLines="None"
                            DataKeyNames="enrolment_fee_id">

                            <Columns>

                                <asp:TemplateField HeaderText="Pay">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkPay" runat="server"
                                            Visible='<%# Convert.ToBoolean(Eval("can_pay")) %>' />
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:BoundField DataField="course_code" HeaderText="Course Code" />
                                <asp:BoundField DataField="course_name" HeaderText="Course Name" />
                                <asp:BoundField DataField="credit_hours" HeaderText="Credits" />
                                <asp:BoundField DataField="total_amount" HeaderText="Course Fee" DataFormatString="RM {0:0.00}" />
                                <asp:BoundField DataField="paid_amount" HeaderText="Paid" DataFormatString="RM {0:0.00}" />
                                <asp:BoundField DataField="balance_amount" HeaderText="Balance" DataFormatString="RM {0:0.00}" />
                                <asp:BoundField DataField="due_date" HeaderText="Due Date" DataFormatString="{0:yyyy-MM-dd}" />
                                <asp:BoundField DataField="payment_status" HeaderText="Status" />

                            </Columns>

                            <EmptyDataTemplate>
                                <div class="text-center text-muted p-3">
                                    No approved course enrolments found for this academic period.
                                </div>
                            </EmptyDataTemplate>

                        </asp:GridView>
                    </div>

                </div>

                <div class="glass-card glass-panel p-4 mb-4 no-print">

                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-credit-card-fill me-2 text-primary"></i>
                        Payment
                    </h5>

                    <p class="mini-help">
                        Full payment clears all selected balances. Monthly / instalment payment records the amount and reduces the balance for the selected course enrolments.
                    </p>

                    <div class="row g-3">

                        <div class="col-md-4">
                            <label class="form-label d-block">Payment Plan</label>
                            <asp:RadioButtonList ID="rblPaymentPlan" runat="server"
                                CssClass="payment-plan-list"
                                RepeatDirection="Horizontal">
                                <asp:ListItem Text="Full Payment" Value="Full" Selected="True" />
                                <asp:ListItem Text="Monthly / Instalment" Value="Instalment" />
                            </asp:RadioButtonList>
                        </div>

                        <div class="col-md-4">
                            <label class="form-label">Payment Method</label>
                            <asp:DropDownList ID="ddlPaymentMethod" runat="server"
                                CssClass="form-select">
                                <asp:ListItem Text="Online Banking (FPX)" Value="Online Banking (FPX)" />
                                <asp:ListItem Text="Debit / Credit Card" Value="Debit / Credit Card" />
                                <asp:ListItem Text="Bank Transfer" Value="Bank Transfer" />
                                <asp:ListItem Text="Cash Counter" Value="Cash Counter" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-4">
                            <label class="form-label">Amount for Monthly / Instalment Payment</label>
                            <asp:TextBox ID="txtAmountPay" runat="server"
                                CssClass="form-control"
                                placeholder="Example: 200.00" />
                        </div>

                        <div class="col-md-4 d-flex align-items-end">
                            <asp:Button ID="btnMakePayment" runat="server"
                                Text="Confirm Payment"
                                CssClass="btn btn-ios-primary w-100"
                                OnClick="btnMakePayment_Click"
                                OnClientClick="return confirm('Confirm payment? The payment record and official receipt will be generated.');" />
                        </div>

                    </div>

                </div>

                <div class="glass-card glass-panel p-4 mb-4 no-print">

                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-receipt me-2 text-primary"></i>
                        Payment History and Saved Receipts
                    </h5>

                    <p class="mini-help">
                        Every confirmed payment is permanently stored in the database and can be reopened as a receipt.
                    </p>

                    <div class="table-responsive">
                        <asp:GridView ID="gvPayments" runat="server"
                            CssClass="table table-bordered table-hover"
                            AutoGenerateColumns="False"
                            GridLines="None"
                            DataKeyNames="payment_id"
                            OnRowCommand="gvPayments_RowCommand">

                            <Columns>
                                <asp:BoundField DataField="payment_date" HeaderText="Payment Date" DataFormatString="{0:yyyy-MM-dd}" />
                                <asp:BoundField DataField="academic_year" HeaderText="Academic Year" />
                                <asp:BoundField DataField="semester" HeaderText="Semester" />
                                <asp:BoundField DataField="amount_paid" HeaderText="Amount Paid" DataFormatString="RM {0:0.00}" />
                                <asp:BoundField DataField="payment_method" HeaderText="Method" />
                                <asp:BoundField DataField="payment_reference" HeaderText="Reference" />
                                <asp:BoundField DataField="receipt_no" HeaderText="Receipt No" />
                                <asp:BoundField DataField="status" HeaderText="Status" />

                                <asp:TemplateField HeaderText="Receipt">
                                    <ItemTemplate>
                                        <asp:Button ID="btnViewReceipt" runat="server"
                                            Text="View Receipt"
                                            CssClass="btn btn-ios-light btn-sm"
                                            CommandName="ViewReceipt"
                                            CommandArgument='<%# Container.DataItemIndex %>' />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>

                            <EmptyDataTemplate>
                                <div class="text-center text-muted p-3">
                                    No payment records found.
                                </div>
                            </EmptyDataTemplate>

                        </asp:GridView>
                    </div>

                </div>

                <asp:Panel ID="pnlReceipt" runat="server"
                    CssClass="receipt-box"
                    Visible="false">

                    <div class="receipt-title">
                        <h3 class="fw-bold mb-1">STUDENT INFORMATION MANAGEMENT SYSTEM</h3>
                        <h5 class="mb-0">OFFICIAL PAYMENT RECEIPT</h5>
                    </div>

                    <table class="table table-bordered">
                        <tr>
                            <th>Student Name</th>
                            <td><asp:Label ID="lblReceiptStudentName" runat="server" Text="-" /></td>
                            <th>Matric Number</th>
                            <td><asp:Label ID="lblReceiptMatric" runat="server" Text="-" /></td>
                        </tr>

                        <tr>
                            <th>Academic Year</th>
                            <td><asp:Label ID="lblReceiptYear" runat="server" Text="-" /></td>
                            <th>Semester</th>
                            <td><asp:Label ID="lblReceiptSemester" runat="server" Text="-" /></td>
                        </tr>

                        <tr>
                            <th>Receipt No</th>
                            <td><asp:Label ID="lblReceiptNo" runat="server" Text="-" /></td>
                            <th>Payment Reference</th>
                            <td><asp:Label ID="lblReceiptReference" runat="server" Text="-" /></td>
                        </tr>

                        <tr>
                            <th>Payment Date</th>
                            <td><asp:Label ID="lblReceiptDate" runat="server" Text="-" /></td>
                            <th>Payment Method</th>
                            <td><asp:Label ID="lblReceiptMethod" runat="server" Text="-" /></td>
                        </tr>

                        <tr>
                            <th>Status</th>
                            <td><asp:Label ID="lblReceiptStatus" runat="server" Text="-" /></td>
                            <th>Total Paid</th>
                            <td>RM <asp:Label ID="lblReceiptAmount" runat="server" Text="0.00" /></td>
                        </tr>
                    </table>

                    <h6 class="fw-bold mt-4">Course Fee Payment Allocation</h6>

                    <div class="table-responsive">
                        <asp:GridView ID="gvReceiptItems" runat="server"
                            CssClass="table table-bordered"
                            AutoGenerateColumns="False"
                            GridLines="None">

                            <Columns>
                                <asp:BoundField DataField="course_code" HeaderText="Course Code" />
                                <asp:BoundField DataField="course_name" HeaderText="Course Name" />
                                <asp:BoundField DataField="total_amount" HeaderText="Course Fee" DataFormatString="RM {0:0.00}" />
                                <asp:BoundField DataField="allocated_amount" HeaderText="Payment Applied" DataFormatString="RM {0:0.00}" />
                            </Columns>

                        </asp:GridView>
                    </div>

                    <div class="d-flex justify-content-between mt-5">
                        <div>
                            <p>Received By:</p>
                            <br />
                            <p>______________________________</p>
                            <p>Finance Office</p>
                        </div>

                        <div>
                            <p>Generated By:</p>
                            <br />
                            <p>______________________________</p>
                            <p>SIMS System</p>
                        </div>
                    </div>

                    <div class="text-center mt-4 no-print">
                        <button type="button" class="btn btn-ios-primary" onclick="PrintReceipt();">
                            Print Receipt
                        </button>
                    </div>

                </asp:Panel>

            </div>

        </div>
    </div>

</form>
</body>
</html>
