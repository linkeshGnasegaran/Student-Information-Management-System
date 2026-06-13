<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="CourseAnalytics.aspx.cs"
    Inherits="Student_Information_Management_System.LECTURER.CourseAnalytics" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Course Analytics</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>

    <style>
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

        .risk-low { color:#15803d; font-weight:800; }
        .risk-medium { color:#92400e; font-weight:800; }
        .risk-high { color:#b91c1c; font-weight:800; }

        .sidebar a i,
        .table-header i,
        .hero-card i {
            color:#2563eb;
        }

        .insight-box {
            background:rgba(37,99,235,.08);
            border-left:5px solid #2563eb;
            border-radius:18px;
            padding:20px;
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

    <a href="CourseAnalytics.aspx" class="active">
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
            <i class="bi bi-graph-up-arrow me-2"></i>
            Course Analytics
        </h2>

        <p class="text-muted mb-0">
            Analyse attendance, marks, pass rate, grade distribution and academic risk.
        </p>
    </div>

    <asp:Label ID="lblMessage" runat="server"
        CssClass="d-block text-center fw-bold mb-3" />

    <div class="glass-card form-card mb-4">
        <div class="form-header">
            <h5 class="fw-bold mb-1">Analytics Filter</h5>
            <div class="mini-help">
                Select an assigned course to generate academic analytics.
            </div>
        </div>

        <div class="form-body">
            <div class="row g-3 align-items-end">

                <div class="col-md-6">
                    <label class="form-label">Assigned Course</label>
                    <asp:DropDownList ID="ddlCourse" runat="server"
                        CssClass="form-select"
                        AutoPostBack="true"
                        OnSelectedIndexChanged="ddlCourse_SelectedIndexChanged" />
                </div>

                <div class="col-md-3">
                    <asp:Button ID="btnRefresh" runat="server"
                        Text="Refresh Analytics"
                        CssClass="btn btn-ios-primary w-100"
                        OnClick="btnRefresh_Click" />
                </div>

                <div class="col-md-3">
                    <asp:Button ID="btnCourseDetails" runat="server"
                        Text="Course Details"
                        CssClass="btn btn-ios-light w-100"
                        OnClick="btnCourseDetails_Click" />
                </div>

            </div>
        </div>
    </div>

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
                <div class="dashboard-icon"><i class="bi bi-calendar-check-fill"></i></div>
                <div class="mini-help">Average Attendance</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblAverageAttendance" runat="server" Text="0%" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-bar-chart-fill"></i></div>
                <div class="mini-help">Average Marks</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblAverageMarks" runat="server" Text="0.00" />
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

    <div class="row g-4 mb-4">

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-check-circle-fill"></i></div>
                <div class="mini-help">Pass Rate</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblPassRate" runat="server" Text="0%" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-x-circle-fill"></i></div>
                <div class="mini-help">Fail Rate</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblFailRate" runat="server" Text="0%" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-trophy-fill"></i></div>
                <div class="mini-help">Highest Mark</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblHighestMark" runat="server" Text="0.00" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-arrow-down-circle-fill"></i></div>
                <div class="mini-help">Lowest Mark</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblLowestMark" runat="server" Text="0.00" />
                </h2>
            </div>
        </div>

    </div>

    <div class="glass-card p-4 mb-4">
        <h5 class="fw-bold mb-3">
            <i class="bi bi-lightbulb-fill me-2 text-primary"></i>
            Lecturer Insight
        </h5>

        <div class="insight-box">
            <asp:Label ID="lblInsight" runat="server" Text="Select a course to generate insight." />
        </div>
    </div>

    <div class="row g-4 mb-4">

        <div class="col-md-6">
            <div class="glass-card table-card h-100">
                <div class="table-header">
                    <h5 class="fw-bold mb-1">
                        <i class="bi bi-award-fill me-2"></i>
                        Grade Distribution
                    </h5>
                    <div class="mini-help">Number of students by grade.</div>
                </div>

                <div class="p-3 table-responsive">
                    <asp:GridView ID="gvGradeDistribution" runat="server"
                        CssClass="table table-bordered table-hover"
                        AutoGenerateColumns="False"
                        GridLines="None">

                        <Columns>
                            <asp:BoundField DataField="grade" HeaderText="Grade" />
                            <asp:BoundField DataField="student_count" HeaderText="Students" />
                            <asp:BoundField DataField="percentage" HeaderText="Percentage %" DataFormatString="{0:0.00}" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>

        <div class="col-md-6">
            <div class="glass-card table-card h-100">
                <div class="table-header">
                    <h5 class="fw-bold mb-1">
                        <i class="bi bi-trophy-fill me-2"></i>
                        Top Students
                    </h5>
                    <div class="mini-help">Highest performing students in selected course.</div>
                </div>

                <div class="p-3 table-responsive">
                    <asp:GridView ID="gvTopStudents" runat="server"
                        CssClass="table table-bordered table-hover"
                        AutoGenerateColumns="False"
                        GridLines="None">

                        <Columns>
                            <asp:BoundField DataField="matric_number" HeaderText="Matric No" />
                            <asp:BoundField DataField="full_name" HeaderText="Student Name" />
                            <asp:BoundField DataField="total_marks" HeaderText="Marks" DataFormatString="{0:0.00}" />
                            <asp:BoundField DataField="grade" HeaderText="Grade" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>

    </div>

    <div class="glass-card table-card">
        <div class="table-header">
            <h5 class="fw-bold mb-1">
                <i class="bi bi-exclamation-octagon-fill me-2"></i>
                Risk Analysis
            </h5>
            <div class="mini-help">
                Students with low attendance, low marks or weak CGPA.
            </div>
        </div>

        <div class="p-3 table-responsive">
            <asp:GridView ID="gvRiskAnalysis" runat="server"
                CssClass="table table-bordered table-hover"
                AutoGenerateColumns="False"
                GridLines="None">

                <Columns>
                    <asp:BoundField DataField="matric_number" HeaderText="Matric No" />
                    <asp:BoundField DataField="full_name" HeaderText="Student Name" />
                    <asp:BoundField DataField="attendance_percentage" HeaderText="Attendance %" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="total_marks" HeaderText="Marks" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="cgpa" HeaderText="CGPA" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="risk_reason" HeaderText="Reason" />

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

</div>

</div>
</div>

</form>
</body>
</html>