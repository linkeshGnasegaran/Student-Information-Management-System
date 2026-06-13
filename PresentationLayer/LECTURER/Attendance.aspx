<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="Attendance.aspx.cs"
    Inherits="Student_Information_Management_System.LECTURER.Attendance" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Attendance Management</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />

  <script src="../../Content/Theme.js"></script>

    <style>
        .risk-low { color:#15803d; font-weight:800; }
        .risk-warning { color:#92400e; font-weight:800; }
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

    <a href="MyStudents.aspx">
        <i class="bi bi-people-fill me-2"></i>My Students
    </a>

    <div class="section-title">Academic</div>

    <a href="Attendance.aspx" class="active">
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
            <i class="bi bi-calendar2-check-fill me-2"></i>
            Attendance Management
        </h2>

        <p class="text-muted mb-0">
            Record, update and monitor student attendance with automatic risk indicators.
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
                <div class="dashboard-icon"><i class="bi bi-check-circle-fill"></i></div>
                <div class="mini-help">Present Today</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblPresentToday" runat="server" Text="0" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-x-circle-fill"></i></div>
                <div class="mini-help">Absent Today</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblAbsentToday" runat="server" Text="0" />
                </h2>
            </div>
        </div>

        <div class="col-md-3">
            <div class="glass-card p-4">
                <div class="dashboard-icon"><i class="bi bi-activity"></i></div>
                <div class="mini-help">Attendance Rate</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblAttendanceRate" runat="server" Text="0%" />
                </h2>
            </div>
        </div>

    </div>

    <div class="glass-card form-card mb-4">
        <div class="form-header">
            <h5 class="fw-bold mb-1">Attendance Filter</h5>
            <div class="mini-help">
                Select course and date to record or update attendance.
            </div>
        </div>

        <div class="form-body">
            <div class="row g-3 align-items-end">

                <div class="col-md-4">
                    <label class="form-label">Assigned Course</label>
                    <asp:DropDownList ID="ddlCourse" runat="server"
                        CssClass="form-select"
                        AutoPostBack="true"
                        OnSelectedIndexChanged="ddlCourse_SelectedIndexChanged" />
                </div>

                <div class="col-md-3">
                    <label class="form-label">Class Date</label>
                    <asp:TextBox ID="txtClassDate" runat="server"
                        CssClass="form-control"
                        TextMode="Date"
                        AutoPostBack="true"
                        OnTextChanged="txtClassDate_TextChanged" />
                </div>

                <div class="col-md-3">
                    <label class="form-label">Search Student</label>
                    <asp:TextBox ID="txtSearch" runat="server"
                        CssClass="form-control"
                        placeholder="Name or matric number..." />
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

    <div class="glass-card p-4 mb-4">
        <h5 class="fw-bold mb-3">
            <i class="bi bi-lightning-charge-fill me-2 text-primary"></i>
            Bulk Attendance Actions
        </h5>

        <asp:Button ID="btnMarkAllPresent" runat="server"
            Text="Mark All Present"
            CssClass="btn btn-ios-primary me-2"
            OnClick="btnMarkAllPresent_Click" />

        <asp:Button ID="btnMarkAllAbsent" runat="server"
            Text="Mark All Absent"
            CssClass="btn btn-ios-warning me-2"
            OnClick="btnMarkAllAbsent_Click" />

        <asp:Button ID="btnSaveAll" runat="server"
            Text="Save Attendance"
            CssClass="btn btn-ios-success"
            OnClick="btnSaveAll_Click" />
    </div>

    <div class="glass-card table-card">
        <div class="table-header">
            <h5 class="fw-bold mb-1">
                <i class="bi bi-people-fill me-2"></i>
                Student Attendance List
            </h5>

            <div class="mini-help">
                Attendance percentage is calculated from recorded class sessions.
            </div>
        </div>

        <div class="p-3 table-responsive">

            <asp:GridView ID="gvAttendance" runat="server"
                CssClass="table table-bordered table-hover"
                AutoGenerateColumns="False"
                GridLines="None"
                DataKeyNames="enrolment_id">

                <Columns>
                    <asp:BoundField DataField="matric_number" HeaderText="Matric No" />
                    <asp:BoundField DataField="full_name" HeaderText="Student Name" />
                    <asp:BoundField DataField="programme_name" HeaderText="Programme" />
                    <asp:BoundField DataField="attendance_percentage" HeaderText="Overall Attendance %" DataFormatString="{0:0.00}" />

                    <asp:TemplateField HeaderText="Status Today">
                        <ItemTemplate>
                            <asp:DropDownList ID="ddlStatus" runat="server"
                                CssClass="form-select">
                                <asp:ListItem Text="Present" Value="Present" />
                                <asp:ListItem Text="Absent" Value="Absent" />
                                <asp:ListItem Text="Late" Value="Late" />
                                <asp:ListItem Text="Excused" Value="Excused" />
                            </asp:DropDownList>

                            <asp:HiddenField ID="hfCurrentStatus" runat="server"
                                Value='<%# Eval("today_status") %>' />
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Remarks">
                        <ItemTemplate>
                            <asp:TextBox ID="txtRemarks" runat="server"
                                CssClass="form-control"
                                Text='<%# Eval("remarks") %>'
                                placeholder="Optional remarks" />
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Risk Flag">
                        <ItemTemplate>
                            <span class='<%# Convert.ToDecimal(Eval("attendance_percentage")) < 70 ? "risk-high" : Convert.ToDecimal(Eval("attendance_percentage")) < 80 ? "risk-warning" : "risk-low" %>'>
                                <%# Convert.ToDecimal(Eval("attendance_percentage")) < 70 ? "HIGH" : Convert.ToDecimal(Eval("attendance_percentage")) < 80 ? "WARNING" : "LOW" %>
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

<script>
    window.onload = function () {
        var rows = document.querySelectorAll("select[id*='ddlStatus']");
        rows.forEach(function (ddl) {
            var hidden = ddl.parentElement.querySelector("input[type='hidden']");
            if (hidden && hidden.value) {
                ddl.value = hidden.value;
            }
        });
    };
</script>

</form>
</body>
</html>