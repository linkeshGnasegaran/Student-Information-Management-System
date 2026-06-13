<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="MyCourses.aspx.cs"
    Inherits="Student_Information_Management_System.LECTURER.MyCourses" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>My Courses</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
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

        .course-card {
            background: rgba(255,255,255,.25);
            backdrop-filter: blur(30px);
            border: 1px solid rgba(255,255,255,.45);
            border-radius: 26px;
            padding: 24px;
            margin-bottom: 18px;
        }

        .course-icon {
            width: 58px;
            height: 58px;
            border-radius: 20px;
            background: linear-gradient(135deg,#2563eb,#22d3ee);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 26px;
        }

        .badge-soft {
            padding: 5px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 800;
            display: inline-block;
        }

        .badge-good {
            background: rgba(34,197,94,.15);
            color: #15803d;
        }

        .badge-warning {
            background: rgba(245,158,11,.18);
            color: #92400e;
        }

        .badge-danger {
            background: rgba(239,68,68,.15);
            color: #b91c1c;
        }

        .course-stat {
            font-size: 13px;
            color: #64748b;
            font-weight: 700;
        }

        .quick-action-wrap {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 14px;
        }
    </style>
</head>

<body>
<form id="form1" runat="server">

<nav class="navbar topbar px-4 py-3">
    <span class="navbar-brand fw-bold text-dark">
        <span class="blue-dot"></span>SIMS Lecturer Portal
    </span>

    <div class="d-flex gap-2">
        <a href="LecturerDashboard.aspx" class="btn btn-ios-light btn-sm">Dashboard</a>

        <asp:Button ID="btnLogout" runat="server"
            Text="Logout"
            CssClass="btn btn-ios-light btn-sm"
            OnClick="btnLogout_Click" />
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

    <a href="MyCourses.aspx" class="active">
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

    <a href="RiskStudents.aspx">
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

    <a href="Reports.aspx">
        <i class="bi bi-file-earmark-bar-graph-fill me-2"></i>Reports
    </a>

</div>

<div class="col-md-10 p-4">

    <div class="glass-card hero-card mb-4">
        <h2 class="fw-bold mb-1">
            <i class="bi bi-book-fill me-2 text-primary"></i>
            My Courses
        </h2>

        <p class="text-muted mb-0">
            View assigned courses, course health, student enrolment, attendance, marks and risk indicators.
        </p>
    </div>

    <asp:Label ID="lblMessage" runat="server"
        CssClass="d-block text-center fw-bold mb-3" />

    <div class="row g-4 mb-4">

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-book-fill"></i>
                </div>

                <div class="mini-help">Assigned Courses</div>

                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblTotalCourses" runat="server" Text="0" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-people-fill"></i>
                </div>

                <div class="mini-help">Registered Students</div>

                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblTotalStudents" runat="server" Text="0" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-calendar-check-fill"></i>
                </div>

                <div class="mini-help">Average Attendance</div>

                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblAverageAttendance" runat="server" Text="0%" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                </div>

                <div class="mini-help">Risk Courses</div>

                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblRiskCourses" runat="server" Text="0" />
                </h2>
            </div>
        </div>

    </div>

    <div class="glass-card form-card mb-4">
        <div class="form-header">
            <h5 class="fw-bold mb-1">Search / Filter Courses</h5>
            <div class="mini-help">
                Search course code, course name, academic year or semester.
            </div>
        </div>

        <div class="form-body">
            <div class="row g-3 align-items-end">

                <div class="col-md-5">
                    <label class="form-label">Search Course</label>
                    <asp:TextBox ID="txtSearch" runat="server"
                        CssClass="form-control"
                        placeholder="Example: Database, CSC101, Semester 1..." />
                </div>

                <div class="col-md-3">
                    <label class="form-label">Semester</label>
                    <asp:DropDownList ID="ddlSemester" runat="server"
                        CssClass="form-select">
                        <asp:ListItem Text="All Semesters" Value="" />
                        <asp:ListItem Text="Semester 1" Value="Semester 1" />
                        <asp:ListItem Text="Semester 2" Value="Semester 2" />
                        <asp:ListItem Text="Semester 3" Value="Semester 3" />
                    </asp:DropDownList>
                </div>

                <div class="col-md-4">
                    <asp:Button ID="btnSearch" runat="server"
                        Text="Search"
                        CssClass="btn btn-ios-primary"
                        OnClick="btnSearch_Click" />

                    <asp:Button ID="btnReset" runat="server"
                        Text="Reset"
                        CssClass="btn btn-ios-light ms-2"
                        OnClick="btnReset_Click" />
                </div>

            </div>
        </div>
    </div>

    <asp:Repeater ID="rptCourses" runat="server">
        <ItemTemplate>

            <div class="course-card">

                <div class="row g-3">

                    <div class="col-md-1">
                        <div class="course-icon">
                            <i class="bi bi-book-fill"></i>
                        </div>
                    </div>

                    <div class="col-md-8">

                        <div class="d-flex gap-2 flex-wrap mb-2">
                            <span class="badge-soft badge-good">
                                <%# Eval("course_code") %>
                            </span>

                            <span class="badge-soft badge-good">
                                <%# Eval("semester") %>
                            </span>

                            <span class="badge-soft badge-good">
                                <%# Eval("academic_year") %>
                            </span>

                            <%# Eval("course_status").ToString() == "Healthy"
                                ? "<span class='badge-soft badge-good'>Healthy</span>"
                                : Eval("course_status").ToString() == "Warning"
                                ? "<span class='badge-soft badge-warning'>Warning</span>"
                                : "<span class='badge-soft badge-danger'>Critical</span>" %>
                        </div>

                        <h5 class="fw-bold mb-2">
                            <%# Eval("course_name") %>
                        </h5>

                        <div class="row course-stat">

                            <div class="col-md-4">
                                <i class="bi bi-people-fill me-1"></i>
                                Students:
                                <%# Eval("student_count") %>
                            </div>

                            <div class="col-md-4">
                                <i class="bi bi-calendar-check-fill me-1"></i>
                                Attendance:
                                <%# Eval("attendance_percentage", "{0:0.00}") %>%
                            </div>

                            <div class="col-md-4">
                                <i class="bi bi-pencil-square me-1"></i>
                                Avg Marks:
                                <%# Eval("average_marks", "{0:0.00}") %>
                            </div>

                            <div class="col-md-4 mt-2">
                                <i class="bi bi-check-circle-fill me-1"></i>
                                Pass Rate:
                                <%# Eval("pass_rate", "{0:0.00}") %>%
                            </div>

                            <div class="col-md-4 mt-2">
                                <i class="bi bi-exclamation-triangle-fill me-1"></i>
                                Risk Students:
                                <%# Eval("risk_students") %>
                            </div>

                            <div class="col-md-4 mt-2">
                                <i class="bi bi-award-fill me-1"></i>
                                Credit Hours:
                                <%# Eval("credit_hours") %>
                            </div>

                        </div>

                    </div>

                    <div class="col-md-3 text-end">

                        <div class="quick-action-wrap justify-content-end">

                            <a class="btn btn-ios-primary btn-sm"
                               href='Attendance.aspx?course_id=<%# Eval("course_id") %>'>
                                Attendance
                            </a>

                            <a class="btn btn-ios-warning btn-sm"
                               href='GradeManagement.aspx?course_id=<%# Eval("course_id") %>'>
                                Grades
                            </a>

                            <a class="btn btn-ios-light btn-sm"
                               href='MyStudents.aspx?course_id=<%# Eval("course_id") %>'>
                                Students
                            </a>

                            <a class="btn btn-ios-light btn-sm"
                               href='CourseAnalytics.aspx?course_id=<%# Eval("course_id") %>'>
                                Analytics
                            </a>

                        </div>

                    </div>

                </div>

            </div>

        </ItemTemplate>
    </asp:Repeater>

</div>

</div>
</div>

</form>
</body>
</html>