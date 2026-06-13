<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="Notifications.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.Notifications" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Notifications</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>


    <style>
        .notification-card {
            background: rgba(255,255,255,.25);
            backdrop-filter: blur(30px);
            border-radius: 24px;
            padding: 20px;
            margin-bottom: 16px;
            border: 1px solid rgba(255,255,255,.45);
            transition: all .25s ease;
        }

        .notification-card:hover {
            transform: translateY(-4px) scale(1.01);
            box-shadow: 0 18px 40px rgba(37,99,235,.13);
        }

        .unread {
            border-left: 6px solid #2563eb;
        }

        .read {
            opacity: .82;
        }

        .notification-icon {
            width: 54px;
            height: 54px;
            border-radius: 18px;
            display: flex;
            justify-content: center;
            align-items: center;
            font-size: 22px;
            color: white;
        }

        .payment {
            background: linear-gradient(135deg,#10b981,#059669);
        }

        .result {
            background: linear-gradient(135deg,#2563eb,#1d4ed8);
        }

        .warning {
            background: linear-gradient(135deg,#ef4444,#dc2626);
        }

        .announcement {
            background: linear-gradient(135deg,#f59e0b,#d97706);
        }

        .attendance {
            background: linear-gradient(135deg,#8b5cf6,#7c3aed);
        }

        .notification-time {
            font-size: 12px;
            color: #64748b;
            margin-top: 8px;
        }

        .filter-box {
            background: rgba(255,255,255,.22);
            backdrop-filter: blur(30px);
            border: 1px solid rgba(255,255,255,.45);
            border-radius: 26px;
            padding: 24px;
            margin-bottom: 24px;
        }

        .notification-empty {
            background: rgba(255,255,255,.25);
            border-radius: 24px;
            padding: 35px;
            text-align: center;
            color: #64748b;
            font-weight: 700;
        }
    </style>
</head>

<body>
<form id="form1" runat="server">

    <nav class="navbar topbar px-4 py-3">
        <span class="navbar-brand fw-bold text-dark">
            <span class="blue-dot"></span>SIMS Student Portal
        </span>

        <div class="d-flex gap-2">
            <a href="StudentDashboard.aspx" class="btn btn-ios-light btn-sm">
                Dashboard
            </a>

            <asp:Button ID="btnLogout" runat="server"
                Text="Logout"
                CssClass="btn btn-ios-light btn-sm"
                OnClick="btnLogout_Click" />
        </div>
    </nav>

    <div class="container-fluid dashboard-shell">
        <div class="row">

            <div class="col-md-2 sidebar p-3">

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

                <a href="PerfomanceReport.aspx">
                    <i class="bi bi-graph-up-arrow me-2"></i>Performance
                </a>

                <div class="section-title">Services</div>

                <a href="FeeStatement.aspx">
                    <i class="bi bi-credit-card-fill me-2"></i>Fee Statement
                </a>

                <a href="Notifications.aspx" class="active">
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

                <div class="hero-card mb-4">
                    <span class="pill">
                        <i class="bi bi-bell-fill me-1"></i>
                        Notification Center
                    </span>

                    <h2 class="fw-bold mt-3 mb-1">
                        Student Notifications
                    </h2>

                    <p class="text-muted mb-0">
                        View academic alerts, payment receipts, results, attendance warnings and university updates.
                    </p>
                </div>

                <div class="row g-4 mb-4">

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-bell-fill"></i>
                            </div>

                            <div class="metric-title">Total Notifications</div>

                            <div class="metric-value">
                                <asp:Label ID="lblTotalNotifications" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">All received notifications.</div>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-envelope-exclamation-fill"></i>
                            </div>

                            <div class="metric-title">Unread</div>

                            <div class="metric-value">
                                <asp:Label ID="lblUnreadNotifications" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">Pending notifications.</div>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-check2-circle"></i>
                            </div>

                            <div class="metric-title">Read</div>

                            <div class="metric-value">
                                <asp:Label ID="lblReadNotifications" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">Completed notifications.</div>
                        </div>
                    </div>

                </div>

                <div class="filter-box">

                    <div class="row g-3 align-items-end">

                        <div class="col-md-4">
                            <label class="form-label">Notification Type</label>

                            <asp:DropDownList ID="ddlType" runat="server"
                                CssClass="form-select">

                                <asp:ListItem Text="All Notifications" Value="" />
                                <asp:ListItem Text="Payment" Value="Payment" />
                                <asp:ListItem Text="Attendance" Value="Attendance" />
                                <asp:ListItem Text="Results" Value="Result" />
                                <asp:ListItem Text="Announcement" Value="Announcement" />
                                <asp:ListItem Text="Warning" Value="Warning" />

                            </asp:DropDownList>
                        </div>

                        <div class="col-md-2">
                            <asp:Button ID="btnFilter" runat="server"
                                Text="Filter"
                                CssClass="btn btn-ios-primary w-100"
                                OnClick="btnFilter_Click" />
                        </div>

                        <div class="col-md-3">
                            <asp:Button ID="btnMarkAll" runat="server"
                                Text="Mark All Read"
                                CssClass="btn btn-ios-success w-100"
                                OnClick="btnMarkAll_Click" />
                        </div>

                        <div class="col-md-3">
                            <asp:Button ID="btnDeleteRead" runat="server"
                                Text="Delete Read"
                                CssClass="btn btn-ios-danger w-100"
                                OnClick="btnDeleteRead_Click"
                                OnClientClick="return confirm('Delete all read notifications?');" />
                        </div>

                    </div>

                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="fw-bold d-block mb-3 text-center">
                </asp:Label>

                <asp:Repeater ID="rptNotifications" runat="server"
                    OnItemCommand="rptNotifications_ItemCommand">

                    <ItemTemplate>

                        <div class='notification-card <%# Convert.ToBoolean(Eval("is_read")) ? "read" : "unread" %>'>

                            <div class="row align-items-center g-3">

                                <div class="col-md-1">

                                    <div class='notification-icon
                                        <%# Eval("type").ToString().Contains("Payment") ? "payment" :
                                        Eval("type").ToString().Contains("Result") ? "result" :
                                        Eval("type").ToString().Contains("Warning") ? "warning" :
                                        Eval("type").ToString().Contains("Attendance") ? "attendance" :
                                        "announcement" %>'>

                                        <i class='<%# Eval("type").ToString().Contains("Payment") ? "bi bi-receipt-cutoff" :
                                            Eval("type").ToString().Contains("Result") ? "bi bi-award-fill" :
                                            Eval("type").ToString().Contains("Warning") ? "bi bi-exclamation-triangle-fill" :
                                            Eval("type").ToString().Contains("Attendance") ? "bi bi-calendar2-check-fill" :
                                            "bi bi-megaphone-fill" %>'>
                                        </i>

                                    </div>

                                </div>

                                <div class="col-md-9">

                                    <div class="d-flex align-items-center gap-2 mb-1">

                                        <h6 class="fw-bold mb-0">
                                            <%# Eval("type") %>
                                        </h6>

                                        <%# Convert.ToBoolean(Eval("is_read")) ? "" : "<span class='pill'>New</span>" %>

                                    </div>

                                    <div>
                                        <%# Eval("message") %>
                                    </div>

                                    <div class="notification-time">
                                        <i class="bi bi-clock me-1"></i>
                                        <%# Convert.ToDateTime(Eval("created_at")).ToString("yyyy-MM-dd HH:mm") %>
                                    </div>

                                </div>

                                <div class="col-md-2 text-end">

                                    <asp:Button ID="btnRead" runat="server"
                                        Text="Mark Read"
                                        CssClass="btn btn-ios-light btn-sm mb-2"
                                        CommandName="Read"
                                        CommandArgument='<%# Eval("notification_id") %>' />

                                    <br />

                                    <asp:Button ID="btnDelete" runat="server"
                                        Text="Delete"
                                        CssClass="btn btn-ios-danger btn-sm"
                                        CommandName="Delete"
                                        CommandArgument='<%# Eval("notification_id") %>'
                                        OnClientClick="return confirm('Delete this notification?');" />

                                </div>

                            </div>

                        </div>

                    </ItemTemplate>

                    <FooterTemplate>
                        <asp:Panel ID="pnlEmpty" runat="server"
                            CssClass="notification-empty"
                            Visible='<%# rptNotifications.Items.Count == 0 %>'>
                            <i class="bi bi-bell-slash-fill fs-1 d-block mb-3"></i>
                            No notifications found.
                        </asp:Panel>
                    </FooterTemplate>

                </asp:Repeater>

            </div>

        </div>
    </div>

</form>
</body>
</html>