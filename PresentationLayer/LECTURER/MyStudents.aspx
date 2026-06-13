<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="MyStudents.aspx.cs"
    Inherits="Student_Information_Management_System.LECTURER.MyStudents" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>My Students</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>

    <style>
        .risk-low { color:#15803d; font-weight:800; }
        .risk-medium { color:#92400e; font-weight:800; }
        .risk-high { color:#b91c1c; font-weight:800; }

        .dashboard-icon {
            width:44px;
            height:44px;
            border-radius:16px;
            background:rgba(37,99,235,.12);
            color:#2563eb;
            display:flex;
            align-items:center;
            justify-content:center;
            font-size:21px;
            margin-bottom:14px;
        }

        .sidebar a i,
        .table-header i,
        .hero-card i {
            color:#2563eb;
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

    <a href="MyCourses.aspx">
        <i class="bi bi-book-fill me-2"></i>My Courses
    </a>

    <a href="MyStudents.aspx" class="active">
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
            <i class="bi bi-people-fill me-2"></i>
            My Students
        </h2>

        <p class="text-muted mb-0">
            View students enrolled in your assigned courses with attendance, marks, CGPA and risk status.
            NRIC/passport is hidden for privacy protection.
        </p>
    </div>

    <asp:Label ID="lblMessage" runat="server"
        CssClass="d-block text-center fw-bold mb-3" />

    <div class="row g-4 mb-4">

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-people-fill"></i></div>
                <div class="mini-help">Total Students</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblTotalStudents" runat="server" Text="0" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-book-fill"></i></div>
                <div class="mini-help">Assigned Courses</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblAssignedCourses" runat="server" Text="0" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-calendar-check-fill"></i></div>
                <div class="mini-help">Avg Attendance</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblAverageAttendance" runat="server" Text="0%" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-exclamation-triangle-fill"></i></div>
                <div class="mini-help">Risk Students</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblRiskStudents" runat="server" Text="0" />
                </h2>
            </div>
        </div>

    </div>

    <div class="glass-card form-card mb-4">
        <div class="form-header">
            <h5 class="fw-bold mb-1">Search / Filter Students</h5>
            <div class="mini-help">
                Filter by course or search student name, matric number, email or programme.
            </div>
        </div>

        <div class="form-body">
            <div class="row g-3 align-items-end">

                <div class="col-md-4">
                    <label class="form-label">Assigned Course</label>
                    <asp:DropDownList ID="ddlCourse" runat="server"
                        CssClass="form-select" />
                </div>

                <div class="col-md-4">
                    <label class="form-label">Search Student</label>
                    <asp:TextBox ID="txtSearch" runat="server"
                        CssClass="form-control"
                        placeholder="Name, matric, email, programme..." />
                </div>

                <div class="col-md-2">
                    <label class="form-label">Risk Level</label>
                    <asp:DropDownList ID="ddlRisk" runat="server"
                        CssClass="form-select">
                        <asp:ListItem Text="All" Value="" />
                        <asp:ListItem Text="High Risk" Value="HIGH" />
                        <asp:ListItem Text="Medium Risk" Value="MEDIUM" />
                        <asp:ListItem Text="Low Risk" Value="LOW" />
                    </asp:DropDownList>
                </div>

                <div class="col-md-2">
                    <asp:Button ID="btnSearch" runat="server"
                        Text="Search"
                        CssClass="btn btn-ios-primary w-100 mb-2"
                        OnClick="btnSearch_Click" />

                    <asp:Button ID="btnReset" runat="server"
                        Text="Reset"
                        CssClass="btn btn-ios-light w-100"
                        OnClick="btnReset_Click" />
                </div>

            </div>
        </div>
    </div>

    <div class="glass-card table-card">
        <div class="table-header">
            <h5 class="fw-bold mb-1">
                <i class="bi bi-people-fill me-2"></i>
                Student Academic List
            </h5>

            <div class="mini-help">
                Shows academic data only. NRIC/passport is not displayed to lecturers.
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
                    <asp:BoundField DataField="course_code" HeaderText="Course Code" />
                    <asp:BoundField DataField="course_name" HeaderText="Course" />
                    <asp:BoundField DataField="email" HeaderText="Email" />
                    <asp:BoundField DataField="phone_number" HeaderText="Phone" />
                    <asp:BoundField DataField="cgpa" HeaderText="CGPA" DataFormatString="{0:0.00}" />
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

                    <asp:TemplateField HeaderText="Action">
                        <ItemTemplate>
                            <a class="btn btn-ios-light btn-sm"
                               href='Messages.aspx?student_id=<%# Eval("student_id") %>'>
                                Message
                            </a>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>

            </asp:GridView>
        </div>
    </div>

</div>

</div>
</div>

</form>
</body>
</html>