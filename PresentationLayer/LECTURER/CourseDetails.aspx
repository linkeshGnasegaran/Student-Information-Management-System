<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="CourseDetails.aspx.cs"
    Inherits="Student_Information_Management_System.LECTURER.CourseDetails" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Course Details</title>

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

        .sidebar a i,
        .table-header i,
        .hero-card i,
        .quick-action-title i {
            color: #2563eb;
        }

        .risk-low {
            color: #15803d;
            font-weight: 800;
        }

        .risk-medium {
            color: #92400e;
            font-weight: 800;
        }

        .risk-high {
            color: #b91c1c;
            font-weight: 800;
        }

        .badge-soft {
            padding: 5px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 800;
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
    </style>
</head>

<body>
<form id="form1" runat="server">

<nav class="navbar topbar px-4 py-3">
    <span class="navbar-brand fw-bold text-dark">
        <span class="blue-dot"></span>SIMS Lecturer Portal
    </span>

    <div class="d-flex gap-2">
        <a href="MyCourses.aspx" class="btn btn-ios-light btn-sm">Back to My Courses</a>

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
            <i class="bi bi-journal-bookmark-fill me-2"></i>
            <asp:Label ID="lblCourseTitle" runat="server" Text="Course Details" />
        </h2>

        <p class="text-muted mb-0">
            Full course overview, enrolled students, attendance status, marks, pass rate and academic risk.
        </p>
    </div>

    <asp:Label ID="lblMessage" runat="server"
        CssClass="d-block text-center fw-bold mb-3" />

    <div class="row g-4 mb-4">

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-people-fill"></i>
                </div>
                <div class="mini-help">Total Students</div>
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
                    <asp:Label ID="lblAvgAttendance" runat="server" Text="0%" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-pencil-square"></i>
                </div>
                <div class="mini-help">Average Marks</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblAvgMarks" runat="server" Text="0.00" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                </div>
                <div class="mini-help">Risk Students</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblRiskStudents" runat="server" Text="0" />
                </h2>
            </div>
        </div>

    </div>

    <div class="row g-4 mb-4">

        <div class="col-md-6">
            <div class="glass-card p-4 h-100">
                <h5 class="fw-bold mb-3">
                    <i class="bi bi-info-circle-fill me-2 text-primary"></i>
                    Course Information
                </h5>

                <table class="table table-borderless mb-0">
                    <tr>
                        <th>Course Code</th>
                        <td><asp:Label ID="lblCourseCode" runat="server" Text="-" /></td>
                    </tr>
                    <tr>
                        <th>Course Name</th>
                        <td><asp:Label ID="lblCourseName" runat="server" Text="-" /></td>
                    </tr>
                    <tr>
                        <th>Credit Hours</th>
                        <td><asp:Label ID="lblCreditHours" runat="server" Text="0" /></td>
                    </tr>
                    <tr>
                        <th>Academic Year</th>
                        <td><asp:Label ID="lblAcademicYear" runat="server" Text="-" /></td>
                    </tr>
                    <tr>
                        <th>Semester</th>
                        <td><asp:Label ID="lblSemester" runat="server" Text="-" /></td>
                    </tr>
                    <tr>
                        <th>Course Status</th>
                        <td><asp:Label ID="lblCourseStatus" runat="server" Text="-" /></td>
                    </tr>
                </table>
            </div>
        </div>

        <div class="col-md-6">
            <div class="glass-card p-4 h-100">
                <h5 class="fw-bold mb-3">
                    <i class="bi bi-bar-chart-fill me-2 text-primary"></i>
                    Performance Summary
                </h5>

                <table class="table table-borderless mb-0">
                    <tr>
                        <th>Pass Rate</th>
                        <td><asp:Label ID="lblPassRate" runat="server" Text="0%" /></td>
                    </tr>
                    <tr>
                        <th>Fail Rate</th>
                        <td><asp:Label ID="lblFailRate" runat="server" Text="0%" /></td>
                    </tr>
                    <tr>
                        <th>Highest Marks</th>
                        <td><asp:Label ID="lblHighestMarks" runat="server" Text="0.00" /></td>
                    </tr>
                    <tr>
                        <th>Lowest Marks</th>
                        <td><asp:Label ID="lblLowestMarks" runat="server" Text="0.00" /></td>
                    </tr>
                    <tr>
                        <th>Attendance Alert Count</th>
                        <td><asp:Label ID="lblAttendanceAlerts" runat="server" Text="0" /></td>
                    </tr>
                    <tr>
                        <th>Academic Alert Count</th>
                        <td><asp:Label ID="lblAcademicAlerts" runat="server" Text="0" /></td>
                    </tr>
                </table>
            </div>
        </div>

    </div>

    <div class="glass-card table-card mb-4">
        <div class="table-header">
            <h5 class="fw-bold mb-1">
                <i class="bi bi-people-fill me-2"></i>
                Registered Students
            </h5>
            <div class="mini-help">
                Student details exclude NRIC/passport for privacy protection.
            </div>
        </div>

        <div class="p-3 table-responsive">
            <asp:GridView ID="gvStudents" runat="server"
                CssClass="table table-bordered table-hover"
                AutoGenerateColumns="False"
                GridLines="None">

                <Columns>
                    <asp:BoundField DataField="matric_number" HeaderText="Matric No" />
                    <asp:BoundField DataField="full_name" HeaderText="Student Name" />
                    <asp:BoundField DataField="programme_name" HeaderText="Programme" />
                    <asp:BoundField DataField="email" HeaderText="Email" />
                    <asp:BoundField DataField="phone_number" HeaderText="Phone" />
                    <asp:BoundField DataField="attendance_percentage" HeaderText="Attendance %" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="total_marks" HeaderText="Marks" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="grade" HeaderText="Grade" />

                    <asp:TemplateField HeaderText="Risk Level">
                        <ItemTemplate>
                            <span class='<%# Eval("risk_level").ToString() == "HIGH" ? "risk-high" : Eval("risk_level").ToString() == "MEDIUM" ? "risk-medium" : "risk-low" %>'>
                                <%# Eval("risk_level") %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <div class="glass-card table-card mb-4">
        <div class="table-header">
            <h5 class="fw-bold mb-1">
                <i class="bi bi-exclamation-octagon-fill me-2"></i>
                Risk Students
            </h5>
            <div class="mini-help">
                Students below attendance or marks threshold.
            </div>
        </div>

        <div class="p-3 table-responsive">
            <asp:GridView ID="gvRiskStudents" runat="server"
                CssClass="table table-bordered table-hover"
                AutoGenerateColumns="False"
                GridLines="None">

                <Columns>
                    <asp:BoundField DataField="matric_number" HeaderText="Matric No" />
                    <asp:BoundField DataField="full_name" HeaderText="Student Name" />
                    <asp:BoundField DataField="attendance_percentage" HeaderText="Attendance %" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="total_marks" HeaderText="Marks" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="risk_reason" HeaderText="Reason" />
                    <asp:BoundField DataField="risk_level" HeaderText="Risk Level" />
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <div class="glass-card p-4">
        <h5 class="fw-bold mb-3 quick-action-title">
            <i class="bi bi-lightning-charge-fill me-2"></i>
            Quick Actions
        </h5>

        <asp:Button ID="btnAttendance" runat="server"
            Text="Take Attendance"
            CssClass="btn btn-ios-primary me-2"
            OnClick="btnAttendance_Click" />

        <asp:Button ID="btnGrades" runat="server"
            Text="Manage Grades"
            CssClass="btn btn-ios-warning me-2"
            OnClick="btnGrades_Click" />

        <asp:Button ID="btnAnalytics" runat="server"
            Text="Course Analytics"
            CssClass="btn btn-ios-light me-2"
            OnClick="btnAnalytics_Click" />

        <asp:Button ID="btnAnnouncement" runat="server"
            Text="Post Announcement"
            CssClass="btn btn-ios-light"
            OnClick="btnAnnouncement_Click" />
    </div>

</div>

</div>
</div>

</form>
</body>
</html>