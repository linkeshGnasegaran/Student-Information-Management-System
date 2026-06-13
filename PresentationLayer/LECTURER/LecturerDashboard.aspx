<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="LecturerDashboard.aspx.cs"
    Inherits="Student_Information_Management_System.Lecturer.LecturerDashboard" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Lecturer Dashboard</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>

   

    <style>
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

        .sidebar a i,
        .table-header i,
        .hero-card i,
        .quick-action-title i {
            color: #2563eb;
        }

        .topbar-user {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-right: 6px;
        }

        .topbar-user i {
            color: #2563eb;
            font-size: 18px;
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

        .logout-wrap {
            position: relative;
            display: inline-flex;
            align-items: center;
        }

        .logout-wrap i {
            position: absolute;
            left: 12px;
            color: #2563eb;
            font-size: 15px;
            pointer-events: none;
            z-index: 2;
        }

        .logout-wrap .btn {
            padding-left: 34px;
        }

        .quick-button-wrap {
            position: relative;
            display: inline-flex;
            align-items: center;
            margin-right: 8px;
            margin-bottom: 8px;
        }

        .quick-button-wrap i {
            position: absolute;
            left: 14px;
            color: #ffffff;
            font-size: 15px;
            pointer-events: none;
            z-index: 2;
        }

        .quick-button-wrap .btn {
            padding-left: 38px;
        }

        .quick-button-wrap.light-icon i {
            color: #2563eb;
        }

        .glass-card h2 i {
            color: #2563eb;
        }

        .mini-help {
            display: flex;
            align-items: center;
            gap: 7px;
        }

        .mini-help i {
            color: #2563eb;
        }
    </style>
</head>

<body>
<form id="form1" runat="server">

    <nav class="navbar topbar px-4 py-3">

        <span class="navbar-brand fw-bold text-dark">
            <span class="blue-dot"></span>SIMS Lecturer Portal
        </span>

        <div class="d-flex align-items-center gap-2">

            <div class="topbar-user">
                <i class="bi bi-person-workspace"></i>
                <asp:Label ID="lblLecturerName"
                    runat="server"
                    CssClass="fw-semibold">
                </asp:Label>
            </div>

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

            <span class="logout-wrap">
                <i class="bi bi-box-arrow-right"></i>
                <asp:Button ID="btnLogout"
                    runat="server"
                    Text="Logout"
                    CssClass="btn btn-ios-light btn-sm"
                    OnClick="btnLogout_Click" />
            </span>

        </div>

    </nav>

    <div class="container-fluid">

        <div class="row">

            <div class="col-md-2 sidebar p-3">

                <div class="section-title">Lecturer</div>

                <a href="LecturerDashboard.aspx" class="active">
                    <i class="bi bi-grid-1x2-fill me-2"></i>
                    Dashboard
                </a>

                <a href="MyProfile.aspx">
                    <i class="bi bi-person-circle me-2"></i>
                    My Profile
                </a>

                <a href="MyCourses.aspx">
                    <i class="bi bi-book-fill me-2"></i>
                    My Courses
                </a>

                <a href="MyStudents.aspx">
                    <i class="bi bi-people-fill me-2"></i>
                    Course Students
                </a>

                <div class="section-title">Academic</div>

                <a href="Attendance.aspx">
                    <i class="bi bi-calendar2-check-fill me-2"></i>
                    Attendance
                </a>

                <a href="GradeManagement.aspx">
                    <i class="bi bi-pencil-square me-2"></i>
                    Grade Management
                </a>

                <a href="CourseAnalytics.aspx">
                    <i class="bi bi-graph-up-arrow me-2"></i>
                    Course Analytics
                </a>

                <a href="RiskStudents.aspx">
                    <i class="bi bi-exclamation-octagon-fill me-2"></i>
                    Risk Students
                </a>

                <div class="section-title">Communication</div>

                <a href="Announcements.aspx">
                    <i class="bi bi-megaphone-fill me-2"></i>
                    Announcements
                </a>

                <a href="Messages.aspx">
                    <i class="bi bi-envelope-fill me-2"></i>
                    Messages
                </a>

                <a href="Notifications.aspx">
                    <i class="bi bi-bell-fill me-2"></i>
                    Notifications
                </a>

                <a href="Reports.aspx">
                    <i class="bi bi-file-earmark-bar-graph-fill me-2"></i>
                    Reports
                </a>

            </div>

            <div class="col-md-10 p-4">

                <div class="glass-card hero-card mb-4">

                    <h2 class="fw-bold mb-1">
                        <i class="bi bi-person-workspace me-2"></i>
                        Welcome,
                        <asp:Label ID="lblWelcome"
                            runat="server">
                        </asp:Label>
                    </h2>

                    <p class="text-muted mb-0">
                        Lecturer Academic Management Dashboard
                    </p>

                </div>

                <div class="row g-4 mb-4">

                    <div class="col-md-3">
                        <div class="glass-card p-4">

                            <div class="dashboard-icon">
                                <i class="bi bi-book-fill"></i>
                            </div>

                            <div class="mini-help">
                                <i class="bi bi-check2-circle"></i>
                                Assigned Courses
                            </div>

                            <h2 class="fw-bold mb-0">
                                <asp:Label ID="lblCourses"
                                    runat="server"
                                    Text="0">
                                </asp:Label>
                            </h2>

                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="glass-card p-4">

                            <div class="dashboard-icon">
                                <i class="bi bi-people-fill"></i>
                            </div>

                            <div class="mini-help">
                                <i class="bi bi-person-lines-fill"></i>
                                Registered Students
                            </div>

                            <h2 class="fw-bold mb-0">
                                <asp:Label ID="lblStudents"
                                    runat="server"
                                    Text="0">
                                </asp:Label>
                            </h2>

                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="glass-card p-4">

                            <div class="dashboard-icon">
                                <i class="bi bi-pencil-square"></i>
                            </div>

                            <div class="mini-help">
                                <i class="bi bi-hourglass-split"></i>
                                Pending Grades
                            </div>

                            <h2 class="fw-bold mb-0">
                                <asp:Label ID="lblPendingGrades"
                                    runat="server"
                                    Text="0">
                                </asp:Label>
                            </h2>

                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="glass-card p-4">

                            <div class="dashboard-icon">
                                <i class="bi bi-exclamation-triangle-fill"></i>
                            </div>

                            <div class="mini-help">
                                <i class="bi bi-bell-fill"></i>
                                Attendance Alerts
                            </div>

                            <h2 class="fw-bold mb-0">
                                <asp:Label ID="lblAlerts"
                                    runat="server"
                                    Text="0">
                                </asp:Label>
                            </h2>

                        </div>
                    </div>

                </div>

                <div class="row g-4 mb-4">

                    <div class="col-lg-6">

                        <div class="glass-card table-card h-100">

                            <div class="table-header">
                                <h5 class="fw-bold mb-1">
                                    <i class="bi bi-calendar-week-fill me-2"></i>
                                    Assigned Classes
                                </h5>

                                <div class="mini-help">
                                    Courses assigned to you for the academic session.
                                </div>
                            </div>

                            <div class="p-3 table-responsive">

                                <asp:GridView ID="gvClasses"
                                    runat="server"
                                    CssClass="table table-bordered table-hover"
                                    AutoGenerateColumns="true"
                                    GridLines="None">
                                </asp:GridView>

                            </div>

                        </div>

                    </div>

                    <div class="col-lg-6">

                        <div class="glass-card table-card h-100">

                            <div class="table-header">
                                <h5 class="fw-bold mb-1">
                                    <i class="bi bi-exclamation-octagon-fill me-2"></i>
                                    Risk Students
                                </h5>

                                <div class="mini-help">
                                    Students requiring academic or attendance attention.
                                </div>
                            </div>

                            <div class="p-3 table-responsive">

                                <asp:GridView ID="gvRiskStudents"
                                    runat="server"
                                    CssClass="table table-bordered table-hover"
                                    AutoGenerateColumns="true"
                                    GridLines="None">
                                </asp:GridView>

                            </div>

                        </div>

                    </div>

                </div>

                <div class="glass-card p-4">

                    <h5 class="fw-bold mb-3 quick-action-title">
                        <i class="bi bi-lightning-charge-fill me-2"></i>
                        Quick Actions
                    </h5>

                    <span class="quick-button-wrap">
                        <i class="bi bi-calendar2-check-fill"></i>
                        <asp:Button ID="btnAttendance"
                            runat="server"
                            Text="Take Attendance"
                            CssClass="btn btn-ios-primary"
                            OnClick="btnAttendance_Click" />
                    </span>

                    <span class="quick-button-wrap">
                        <i class="bi bi-pencil-square"></i>
                        <asp:Button ID="btnGrades"
                            runat="server"
                            Text="Manage Grades"
                            CssClass="btn btn-ios-warning"
                            OnClick="btnGrades_Click" />
                    </span>

                    <span class="quick-button-wrap light-icon">
                        <i class="bi bi-megaphone-fill"></i>
                        <asp:Button ID="btnAnnouncement"
                            runat="server"
                            Text="Post Announcement"
                            CssClass="btn btn-ios-light"
                            OnClick="btnAnnouncement_Click" />
                    </span>

                    <span class="quick-button-wrap light-icon">
                        <i class="bi bi-envelope-fill"></i>
                        <asp:Button ID="btnMessages"
                            runat="server"
                            Text="Messages"
                            CssClass="btn btn-ios-light"
                            OnClick="btnMessages_Click" />
                    </span>

                </div>

            </div>

        </div>

    </div>

</form>
</body>
</html>