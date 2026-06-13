<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="StudentDashboard.aspx.cs"
    Inherits="Student_Information_Management_System.Student.StudentDashboard" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Student Dashboard</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>


    <style>
        .dashboard-shell {
            min-height: calc(100vh - 65px);
        }

        /* Uses the same liquid-glass background from SIMSTheme.css as Lecturer Dashboard */
        .metric-card,
        .glass-panel {
            border-radius: 26px;
            transition: .25s ease;
        }

        .metric-card {
            padding: 24px;
            min-height: 155px;
        }

        .metric-card:hover,
        .glass-panel:hover,
        .action-tile:hover {
            transform: translateY(-4px);
            border-color: rgba(37,99,235,.35);
            box-shadow: 0 16px 35px rgba(37,99,235,.12);
        }

        .metric-icon {
            width: 46px;
            height: 46px;
            border-radius: 16px;
            background: rgba(37,99,235,.12);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 22px;
            margin-bottom: 16px;
            color: #2563eb;
        }

        .metric-title {
            color: #64748b;
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 6px;
        }

        .metric-value {
            font-size: 34px;
            font-weight: 850;
            color: #0f172a;
            line-height: 1;
        }

        .metric-note {
            font-size: 13px;
            color: #64748b;
            margin-top: 10px;
        }

        /* Quick-action boxes also use the same blue liquid-glass card style */
        .action-tile {
            display: block;
            height: 100%;
            text-decoration: none;
            color: inherit;
            border-radius: 22px;
            padding: 18px;
            transition: .25s ease;
            font-weight: 600;
            min-height: 75px;
        }

        .action-tile:hover {
            color: #2563eb;
        }

        /* Remove Bootstrap table white backgrounds so the glass card is visible */
        .glass-panel .table {
            --bs-table-bg: transparent;
            --bs-table-color: inherit;
            --bs-table-hover-bg: rgba(37,99,235,.08);
            --bs-table-hover-color: inherit;
            --bs-table-border-color: rgba(37,99,235,.14);
        }

        .glass-panel .table th {
            background: rgba(191,219,254,.42);
            color: #1e3a8a;
        }

        .glass-panel .table td {
            background: transparent;
        }

        .action-tile i,
        .sidebar a i,
        .hero-card .btn i,
        .glass-panel h5 i,
        .pill i {
            color: #2563eb;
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

        .table-responsive {
            border-radius: 16px;
            overflow: hidden;
        }

        .table {
            margin-bottom: 0;
        }

        .table th {
            background: rgba(241,245,249,.85);
            color: #334155;
            font-size: 13px;
        }

        .table td {
            vertical-align: middle;
            font-size: 14px;
        }

        .warning-panel {
            border-radius: 22px;
            background: rgba(220,38,38,.08);
            border: 1px solid rgba(220,38,38,.18);
            color: #991b1b;
        }

        .good-panel {
            border-radius: 22px;
            background: rgba(22,163,74,.08);
            border: 1px solid rgba(22,163,74,.18);
            color: #166534;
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

            <span class="topbar-button-wrap">
                <i class="bi bi-bell-fill"></i>
                <asp:Button ID="btnNotification" runat="server"
                    Text="Notifications"
                    CssClass="btn btn-ios-light btn-sm topbar-icon-button"
                    OnClick="btnNotification_Click" />
            </span>

            <span class="topbar-button-wrap">
                <i class="bi bi-envelope-fill"></i>
                <asp:Button ID="btnMessages" runat="server"
                    Text="Messages"
                    CssClass="btn btn-ios-light btn-sm topbar-icon-button"
                    OnClick="btnMessages_Click" />
            </span>

            <span class="topbar-button-wrap">
                <i class="bi bi-box-arrow-right"></i>
                <asp:Button ID="btnLogout" runat="server"
                    Text="Logout"
                    CssClass="btn btn-ios-light btn-sm topbar-icon-button"
                    OnClick="btnLogout_Click" />
            </span>

        </div>

    </nav>

    <div class="container-fluid dashboard-shell">
        <div class="row">

            <div class="col-md-2 sidebar p-3">

                <div class="section-title">Student</div>

                <a href="StudentDashboard.aspx" class="active">
                    <i class="bi bi-grid-1x2-fill me-2"></i>
                    Dashboard
                </a>

                <a href="MyProfile.aspx">
                    <i class="bi bi-person-circle me-2"></i>
                    My Profile
                </a>

                <a href="CourseRegistration.aspx">
                    <i class="bi bi-journal-plus me-2"></i>
                    Course Registration
                </a>

                <div class="section-title">Academic</div>

                <a href="MyAttendance.aspx">
                    <i class="bi bi-calendar2-check-fill me-2"></i>
                    My Attendance
                </a>

                <a href="MyResults.aspx">
                    <i class="bi bi-award-fill me-2"></i>
                    My Results
                </a>

                <a href="AcademicTranscript.aspx">
                    <i class="bi bi-file-earmark-text-fill me-2"></i>
                    Transcript
                </a>

                <a href="PerformanceReport.aspx">
                    <i class="bi bi-graph-up-arrow me-2"></i>
                    Performance
                </a>

                <div class="section-title">Services</div>

                <a href="FeeStatement.aspx">
                    <i class="bi bi-credit-card-fill me-2"></i>
                    Fee Statement
                </a>

                <a href="Notifications.aspx">
                    <i class="bi bi-bell-fill me-2"></i>
                    Notifications
                </a>

                <a href="Messages.aspx">
                    <i class="bi bi-envelope-fill me-2"></i>
                    Messages
                </a>

                <a href="Announcements.aspx">
                    <i class="bi bi-megaphone-fill me-2"></i>
                    Announcements
                </a>

                <a href="AIAssistant.aspx">
                    <i class="bi bi-robot me-2"></i>AI Assistant
                </a>

            </div>

            <div class="col-md-10 p-4">

                <div class="glass-card hero-card mb-4">
                    <div class="d-flex justify-content-between align-items-start flex-wrap gap-3">
                        <div>
                            <span class="pill">
                                <i class="bi bi-mortarboard-fill me-1"></i>
                                Student Portal
                            </span>

                            <h2 class="fw-bold mt-3 mb-1">
                                Welcome,
                                <asp:Label ID="lblStudentName" runat="server" Text="Student" />
                            </h2>

                            <p class="text-muted mb-0">
                                <i class="bi bi-person-badge-fill me-1 text-primary"></i>
                                <asp:Label ID="lblMatric" runat="server" Text="Matric No" />
                                ·
                                <i class="bi bi-building-fill me-1 text-primary"></i>
                                <asp:Label ID="lblProgramme" runat="server" Text="Programme" />
                            </p>
                        </div>

                        <div class="d-flex gap-2">
                            <a href="MyProfile.aspx" class="btn btn-ios-primary">
                                <i class="bi bi-person-circle me-1"></i>
                                View Profile
                            </a>

                            <a href="CourseRegistration.aspx" class="btn btn-ios-light">
                                <i class="bi bi-journal-plus me-1"></i>
                                Register Course
                            </a>
                        </div>
                    </div>
                </div>

                <asp:Panel ID="pnlWarning" runat="server"
                    CssClass="glass-panel warning-panel p-3 mb-4 fw-bold"
                    Visible="false">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>
                    Academic Warning:
                    Your CGPA or attendance is below the recommended academic requirement.
                    Please contact your lecturer or HOP for guidance.
                </asp:Panel>

                <asp:Panel ID="pnlGoodStanding" runat="server"
                    CssClass="glass-panel good-panel p-3 mb-4 fw-bold"
                    Visible="false">
                    <i class="bi bi-check-circle-fill me-2"></i>
                    Academic Standing: Good. Keep maintaining your performance and attendance.
                </asp:Panel>

                <div class="row g-4 mb-4">

                    <div class="col-md-3">
                        <div class="glass-card metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-award-fill"></i>
                            </div>

                            <div class="metric-title">Current CGPA</div>

                            <div class="metric-value">
                                <asp:Label ID="lblCGPA" runat="server" Text="0.00" />
                            </div>

                            <div class="metric-note">
                                Calculated from course marks
                            </div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="glass-card metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-calendar2-check-fill"></i>
                            </div>

                            <div class="metric-title">Attendance</div>

                            <div class="metric-value">
                                <asp:Label ID="lblAttendance" runat="server" Text="0%" />
                            </div>

                            <div class="metric-note">
                                Present attendance percentage
                            </div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="glass-card metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-book-fill"></i>
                            </div>

                            <div class="metric-title">Active Courses</div>

                            <div class="metric-value">
                                <asp:Label ID="lblCourses" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">
                                Approved enrolments
                            </div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="glass-card metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-credit-card-fill"></i>
                            </div>

                            <div class="metric-title">Fee Balance</div>

                            <div class="metric-value">
                                RM <asp:Label ID="lblFeeBalance" runat="server" Text="0.00" />
                            </div>

                            <div class="metric-note">
                                Outstanding balance
                            </div>
                        </div>
                    </div>

                </div>

                <div class="row g-4 mb-4">

                    <div class="col-lg-6">
                        <div class="glass-card glass-panel p-2 h-100">
                            <h5 class="fw-bold mb-2">
                                <i class="bi bi-book-fill me-2"></i>
                                Current Courses
                            </h5>

                            <p class="mini-help">
                                Approved enrolled courses for current academic records.
                            </p>

                            <div class="table-responsive">
                                <asp:GridView ID="gvCurrentCourses" runat="server"
                                    CssClass="table table-bordered table-hover"
                                    AutoGenerateColumns="False"
                                    GridLines="None">
                                    <Columns>
                                        <asp:BoundField DataField="course_code" HeaderText="Code" />
                                        <asp:BoundField DataField="course_name" HeaderText="Course" />
                                        <asp:BoundField DataField="credit_hours" HeaderText="Credits" />
                                        <asp:BoundField DataField="semester" HeaderText="Semester" />
                                    </Columns>
                                </asp:GridView>
                            </div>
                        </div>
                    </div>

                    <div class="col-lg-6">
                        <div class="glass-card glass-panel p-4 h-100">
                            <h5 class="fw-bold mb-2">
                                <i class="bi bi-award-fill me-2"></i>
                                Latest Results
                            </h5>

                            <p class="mini-help">
                                Recently published academic marks.
                            </p>

                            <div class="table-responsive">
                                <asp:GridView ID="gvLatestResults" runat="server"
                                    CssClass="table table-bordered table-hover"
                                    AutoGenerateColumns="False"
                                    GridLines="None">
                                    <Columns>
                                        <asp:BoundField DataField="course_code" HeaderText="Code" />
                                        <asp:BoundField DataField="course_name" HeaderText="Course" />
                                        <asp:BoundField DataField="total_marks" HeaderText="Total" DataFormatString="{0:0.00}" />
                                        <asp:BoundField DataField="grade" HeaderText="Grade" />
                                        <asp:BoundField DataField="grade_point" HeaderText="Point" DataFormatString="{0:0.00}" />
                                    </Columns>
                                </asp:GridView>
                            </div>
                        </div>
                    </div>

                </div>

                <div class="row g-4 mb-4">

                    <div class="col-lg-6">
                        <div class="glass-card glass-panel p-4 h-100">
                            <h5 class="fw-bold mb-2">
                                <i class="bi bi-bell-fill me-2"></i>
                                Latest Notifications
                            </h5>

                            <p class="mini-help">
                                Academic updates and alerts.
                            </p>

                            <div class="table-responsive">
                                <asp:GridView ID="gvNotifications" runat="server"
                                    CssClass="table table-bordered table-hover"
                                    AutoGenerateColumns="False"
                                    GridLines="None">
                                    <Columns>
                                        <asp:BoundField DataField="type" HeaderText="Type" />
                                        <asp:BoundField DataField="message" HeaderText="Message" />
                                        <asp:BoundField DataField="created_at" HeaderText="Date" DataFormatString="{0:yyyy-MM-dd}" />
                                    </Columns>
                                </asp:GridView>
                            </div>
                        </div>
                    </div>

                    <div class="col-lg-6">
                        <div class="glass-card glass-panel p-4 h-100">
                            <h5 class="fw-bold mb-2">
                                <i class="bi bi-megaphone-fill me-2"></i>
                                Announcements
                            </h5>

                            <p class="mini-help">
                                General and course-specific announcements.
                            </p>

                            <div class="table-responsive">
                                <asp:GridView ID="gvAnnouncements" runat="server"
                                    CssClass="table table-bordered table-hover"
                                    AutoGenerateColumns="False"
                                    GridLines="None">
                                    <Columns>
                                        <asp:BoundField DataField="title" HeaderText="Title" />
                                        <asp:BoundField DataField="course_name" HeaderText="Course" />
                                        <asp:BoundField DataField="posted_at" HeaderText="Date" DataFormatString="{0:yyyy-MM-dd}" />
                                    </Columns>
                                </asp:GridView>
                            </div>
                        </div>
                    </div>

                </div>

                <div class="glass-card glass-panel p-4">
                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-lightning-charge-fill me-2 text-primary"></i>
                        Quick Actions
                    </h5>

                    <p class="mini-help">
                        Access your main academic services quickly.
                    </p>

                    <div class="row g-3">
                        <div class="col-md-2">
                            <a class="glass-card action-tile" href="CourseRegistration.aspx">
                                <i class="bi bi-journal-plus me-2"></i>
                                Course Registration
                            </a>
                        </div>

                        <div class="col-md-2">
                            <a class="glass-card action-tile" href="MyAttendance.aspx">
                                <i class="bi bi-calendar2-check-fill me-2"></i>
                                Attendance
                            </a>
                        </div>

                        <div class="col-md-2">
                            <a class="glass-card action-tile" href="MyResults.aspx">
                                <i class="bi bi-award-fill me-2"></i>
                                Results
                            </a>
                        </div>

                        <div class="col-md-2">
                            <a class="glass-card action-tile" href="AcademicTranscript.aspx">
                                <i class="bi bi-file-earmark-text-fill me-2"></i>
                                Transcript
                            </a>
                        </div>

                        <div class="col-md-2">
                            <a class="glass-card action-tile" href="FeeStatement.aspx">
                                <i class="bi bi-credit-card-fill me-2"></i>
                                Fees
                            </a>
                        </div>

                        <div class="col-md-2">
                            <a class="glass-card action-tile" href="Messages.aspx">
                                <i class="bi bi-envelope-fill me-2"></i>
                                Messages
                            </a>
                        </div>
                    </div>
                </div>

            </div>

        </div>
    </div>

</form>
</body>
</html>