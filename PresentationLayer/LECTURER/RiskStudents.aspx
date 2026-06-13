<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="RiskStudents.aspx.cs"
    Inherits="Student_Information_Management_System.LECTURER.RiskStudents" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Risk Students</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />

    <script src="../../Content/Theme.js"></script>

    <style>
        .risk-medium {
            color: #d97706;
            font-weight: 800;
        }

        .risk-high {
            color: #dc2626;
            font-weight: 800;
        }

        .dashboard-icon {
            width: 44px;
            height: 44px;
            border-radius: 16px;
            background: rgba(37,99,235,.12);
            color: #2563eb;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 21px;
            margin-bottom: 14px;
        }

        .warning-box {
            background: #fff8e1;
            border-left: 5px solid #f59e0b;
            padding: 15px;
            border-radius: 12px;
            color: #78350f;
        }

        .warning-box b,
        .warning-box li {
            color: #78350f;
        }

        .critical-box {
            background: #fef2f2;
            border-left: 5px solid #dc2626;
            padding: 15px;
            border-radius: 12px;
            color: #7f1d1d;
        }

        .critical-box b,
        .critical-box li {
            color: #7f1d1d;
        }

        .topbar-button-wrap {
            position: relative;
            display: inline-flex;
            align-items: center;
        }

        .topbar-button-wrap i {
            position: absolute;
            left: 12px;
            color: #2563eb;
            font-size: 15px;
            z-index: 2;
            pointer-events: none;
        }

        .topbar-icon-button {
            padding-left: 34px !important;
        }

        .sidebar a i,
        .hero-card i,
        .form-header i,
        .table-header i {
            color: #2563eb;
        }

        /* =====================================================
           DARK THEME FIX FOR THIS PAGE
        ===================================================== */

        body[data-theme="dark"] .warning-box {
            background: rgba(245, 158, 11, 0.16) !important;
            border-left: 5px solid #fbbf24 !important;
            color: #fde68a !important;
        }

        body[data-theme="dark"] .warning-box b,
        body[data-theme="dark"] .warning-box li {
            color: #fde68a !important;
        }

        body[data-theme="dark"] .critical-box {
            background: rgba(220, 38, 38, 0.16) !important;
            border-left: 5px solid #f87171 !important;
            color: #fecaca !important;
        }

        body[data-theme="dark"] .critical-box b,
        body[data-theme="dark"] .critical-box li {
            color: #fecaca !important;
        }

        body[data-theme="dark"] .risk-medium {
            color: #fbbf24 !important;
        }

        body[data-theme="dark"] .risk-high {
            color: #f87171 !important;
        }

        body[data-theme="dark"] .dashboard-icon {
            background: rgba(37,99,235,.20) !important;
            color: #60a5fa !important;
        }

        body[data-theme="dark"] .btn-warning {
            background: #f59e0b !important;
            border-color: #f59e0b !important;
            color: #111827 !important;
            font-weight: 700;
        }

        body[data-theme="dark"] .btn-primary {
            background: #2563eb !important;
            border-color: #2563eb !important;
            color: #ffffff !important;
            font-weight: 700;
        }

        body[data-theme="dark"] .text-danger {
            color: #f87171 !important;
        }

        body[data-theme="dark"] .form-header,
        body[data-theme="dark"] .table-header {
            background: #1e1e1e !important;
            color: #ffffff !important;
            border-color: #333333 !important;
        }

        body[data-theme="dark"] .form-body {
            background: #1e1e1e !important;
            color: #ffffff !important;
        }
    </style>
</head>

<body>
<form id="form1" runat="server">

<nav class="navbar topbar px-4 py-3">

    <span class="navbar-brand fw-bold text-dark">
        <span class="blue-dot"></span> SIMS Lecturer Portal
    </span>

    <div class="d-flex gap-2">

        <span class="topbar-button-wrap">
            <i class="bi bi-bell-fill"></i>
            <a href="Notifications.aspx"
               class="btn btn-ios-light btn-sm topbar-icon-button">
                Notifications
            </a>
        </span>

        <span class="topbar-button-wrap">
            <i class="bi bi-envelope-fill"></i>
            <a href="Messages.aspx"
               class="btn btn-ios-light btn-sm topbar-icon-button">
                Messages
            </a>
        </span>

        <span class="topbar-button-wrap">
            <i class="bi bi-box-arrow-right"></i>
            <asp:LinkButton ID="lnkTopLogout"
                runat="server"
                CssClass="btn btn-ios-light btn-sm topbar-icon-button"
                OnClick="btnLogout_Click">
                Logout
            </asp:LinkButton>
        </span>

    </div>

</nav>

<div class="container-fluid">
<div class="row">

<div class="col-md-2 sidebar p-3">

    <div class="section-title">Lecturer</div>

    <a href="LecturerDashboard.aspx">
        <i class="bi bi-grid-1x2-fill me-2"></i>Dashboard
    </a>

    <a href="MyProfile.aspx">
        <i class="bi bi-person-circle me-2"></i>My Profile
    </a>

    <a href="MyCourses.aspx">
        <i class="bi bi-book-fill me-2"></i>My Courses
    </a>

    <a href="MyStudents.aspx">
        <i class="bi bi-people-fill me-2"></i>My Students
    </a>

    <div class="section-title">Academic</div>

    <a href="Attendance.aspx">
        <i class="bi bi-calendar2-check-fill me-2"></i>Attendance
    </a>

    <a href="GradeManagement.aspx">
        <i class="bi bi-pencil-square me-2"></i>Grade Management
    </a>

    <a href="CourseAnalytics.aspx">
        <i class="bi bi-graph-up-arrow me-2"></i>Course Analytics
    </a>

    <a href="RiskStudents.aspx" class="active">
        <i class="bi bi-exclamation-octagon-fill me-2"></i>Risk Students
    </a>

    <div class="section-title">Communication</div>

    <a href="Announcements.aspx">
        <i class="bi bi-megaphone-fill me-2"></i>Announcements
    </a>

    <a href="Messages.aspx">
        <i class="bi bi-envelope-fill me-2"></i>Messages
    </a>

    <a href="Notifications.aspx">
        <i class="bi bi-bell-fill me-2"></i>Notifications
    </a>

    <div class="section-title">Reports</div>

    <a href="Reports.aspx">
        <i class="bi bi-file-earmark-bar-graph-fill me-2"></i>Reports
    </a>


</div>

<div class="col-md-10 p-4">

    <div class="glass-card hero-card mb-4">
        <h2 class="fw-bold">
            <i class="bi bi-shield-exclamation me-2"></i>
            Academic Risk Monitoring
        </h2>

        <p class="text-muted mb-0">
            Early detection system for students with poor attendance,
            weak academic performance and low CGPA.
        </p>
    </div>

    <div class="row g-4 mb-4">

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-people-fill"></i>
                </div>

                <div class="mini-help">Total Risk Students</div>

                <h2>
                    <asp:Label ID="lblTotalStudents" runat="server" Text="0" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-exclamation-circle-fill"></i>
                </div>

                <div class="mini-help">Medium Risk</div>

                <h2>
                    <asp:Label ID="lblMediumRisk" runat="server" Text="0" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-exclamation-octagon-fill"></i>
                </div>

                <div class="mini-help">High Risk</div>

                <h2>
                    <asp:Label ID="lblHighRisk" runat="server" Text="0" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-bell-fill"></i>
                </div>

                <div class="mini-help">Warnings Sent</div>

                <h2>
                    <asp:Label ID="lblWarnings" runat="server" Text="0" />
                </h2>
            </div>
        </div>

    </div>

    <div class="glass-card form-card mb-4">

        <div class="form-header">
            <h5 class="fw-bold">
                <i class="bi bi-funnel-fill me-2"></i>
                Student Risk Filters
            </h5>
        </div>

        <div class="form-body">
            <div class="row g-3 align-items-end">

                <div class="col-md-4">
                    <label class="form-label">Course</label>
                    <asp:DropDownList ID="ddlCourse"
                        runat="server"
                        CssClass="form-select"
                        AutoPostBack="true"
                        OnSelectedIndexChanged="ddlCourse_SelectedIndexChanged">
                    </asp:DropDownList>
                </div>

                <div class="col-md-3">
                    <label class="form-label">Risk Level</label>
                    <asp:DropDownList ID="ddlRiskLevel"
                        runat="server"
                        CssClass="form-select">
                        <asp:ListItem Text="All" Value="" />
                        <asp:ListItem Text="High Risk" Value="HIGH" />
                        <asp:ListItem Text="Medium Risk" Value="MEDIUM" />
                    </asp:DropDownList>
                </div>

                <div class="col-md-3">
                    <label class="form-label">Search Student</label>
                    <asp:TextBox ID="txtSearch"
                        runat="server"
                        CssClass="form-control"
                        placeholder="Name / Matric No" />
                </div>

                <div class="col-md-2">
                    <asp:Button ID="btnSearch"
                        runat="server"
                        Text="Search"
                        CssClass="btn btn-ios-primary w-100 mb-2"
                        OnClick="btnSearch_Click" />

                    <asp:Button ID="btnReset"
                        runat="server"
                        Text="Reset"
                        CssClass="btn btn-ios-light w-100"
                        OnClick="btnReset_Click" />
                </div>

            </div>
        </div>

    </div>

    <div class="warning-box mb-3">
        <b>
            <i class="bi bi-exclamation-circle-fill me-1"></i>
            Medium Risk Criteria
        </b>

        <ul class="mb-0 mt-2">
            <li>Attendance below 80%</li>
            <li>Total marks below 60</li>
            <li>CGPA below 2.50</li>
        </ul>
    </div>

    <div class="critical-box mb-4">
        <b>
            <i class="bi bi-exclamation-octagon-fill me-1"></i>
            High Risk Criteria
        </b>

        <ul class="mb-0 mt-2">
            <li>Attendance below 70%</li>
            <li>Total marks below 50</li>
            <li>CGPA below 2.00</li>
        </ul>
    </div>

    <div class="glass-card table-card">

        <div class="table-header">
            <h5 class="fw-bold">
                <i class="bi bi-people-fill me-2"></i>
                At-Risk Students
            </h5>

            <div class="mini-help">
                Students requiring academic intervention.
            </div>
        </div>

        <div class="p-3 table-responsive">

            <asp:GridView ID="gvRiskStudents"
                runat="server"
                AutoGenerateColumns="False"
                CssClass="table table-bordered table-hover"
                DataKeyNames="student_id">

                <Columns>

                    <asp:BoundField DataField="matric_number" HeaderText="Matric No" />
                    <asp:BoundField DataField="full_name" HeaderText="Student Name" />
                    <asp:BoundField DataField="course_code" HeaderText="Course" />
                    <asp:BoundField DataField="attendance_percentage" HeaderText="Attendance %" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="total_marks" HeaderText="Marks" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="cgpa" HeaderText="CGPA" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="risk_reason" HeaderText="Risk Reason" />

                    <asp:TemplateField HeaderText="Risk Level">
                        <ItemTemplate>
                            <span class='<%# Eval("risk_level").ToString()=="HIGH" ? "risk-high" : "risk-medium" %>'>
                                <%# Eval("risk_level") %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Action">
                        <ItemTemplate>

                            <asp:Button ID="btnWarning"
                                runat="server"
                                Text="Issue Warning"
                                CssClass="btn btn-warning btn-sm mb-1"
                                CommandArgument='<%# Eval("student_id") %>'
                                OnClick="btnWarning_Click" />

                            <asp:Button ID="btnNotify"
                                runat="server"
                                Text="Notify"
                                CssClass="btn btn-primary btn-sm"
                                CommandArgument='<%# Eval("student_id") %>'
                                OnClick="btnNotify_Click" />

                        </ItemTemplate>
                    </asp:TemplateField>

                </Columns>

            </asp:GridView>

        </div>

    </div>

    <asp:Label ID="lblMessage"
        runat="server"
        CssClass="fw-bold mt-3 d-block">
    </asp:Label>

</div>

</div>
</div>

</form>
</body>
</html>