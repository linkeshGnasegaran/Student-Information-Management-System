<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="GradeManagement.aspx.cs"
    Inherits="Student_Information_Management_System.LECTURER.GradeManagement" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Grade Management</title>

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

    <a href="GradeManagement.aspx" class="active">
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
            <i class="bi bi-pencil-square me-2"></i>
            Grade Management
        </h2>

        <p class="text-muted mb-0">
            Enter, update and calculate coursework, final exam, total marks, grade and grade point.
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
                <div class="dashboard-icon"><i class="bi bi-bar-chart-fill"></i></div>
                <div class="mini-help">Average Mark</div>
                <h2 class="fw-bold mb-0">
                    <asp:Label ID="lblAverageMark" runat="server" Text="0.00" />
                </h2>
            </div>
        </div>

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

    </div>

    <div class="glass-card form-card mb-4">
        <div class="form-header">
            <h5 class="fw-bold mb-1">Course Filter</h5>
            <div class="mini-help">
                Select course to enter or update student marks.
            </div>
        </div>

        <div class="form-body">
            <div class="row g-3 align-items-end">

                <div class="col-md-5">
                    <label class="form-label">Assigned Course</label>
                    <asp:DropDownList ID="ddlCourse" runat="server"
                        CssClass="form-select"
                        AutoPostBack="true"
                        OnSelectedIndexChanged="ddlCourse_SelectedIndexChanged" />
                </div>

                <div class="col-md-4">
                    <label class="form-label">Search Student</label>
                    <asp:TextBox ID="txtSearch" runat="server"
                        CssClass="form-control"
                        placeholder="Search name or matric number..." />
                </div>

                <div class="col-md-3">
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

    <div class="glass-card p-4 mb-4">
        <h5 class="fw-bold mb-3">
            <i class="bi bi-lightning-charge-fill me-2 text-primary"></i>
            Grade Actions
        </h5>

        <asp:Button ID="btnCalculateAll" runat="server"
            Text="Calculate All Grades"
            CssClass="btn btn-ios-primary me-2"
            OnClick="btnCalculateAll_Click" />

        <asp:Button ID="btnSaveAll" runat="server"
            Text="Save / Update Marks"
            CssClass="btn btn-ios-success me-2"
            OnClick="btnSaveAll_Click" />

        <asp:Button ID="btnClearDraft" runat="server"
            Text="Clear Unsaved Fields"
            CssClass="btn btn-ios-light"
            OnClick="btnClearDraft_Click" />
    </div>

    <div class="glass-card table-card">
        <div class="table-header">
            <h5 class="fw-bold mb-1">
                <i class="bi bi-award-fill me-2"></i>
                Student Marks Entry
            </h5>

            <div class="mini-help">
                Total = Coursework + Final Exam. Grade and grade point are generated automatically.
            </div>
        </div>

        <div class="p-3 table-responsive">

            <asp:GridView ID="gvGrades" runat="server"
                CssClass="table table-bordered table-hover"
                AutoGenerateColumns="False"
                GridLines="None"
                DataKeyNames="enrolment_id">

                <Columns>
                    <asp:BoundField DataField="matric_number" HeaderText="Matric No" />
                    <asp:BoundField DataField="full_name" HeaderText="Student Name" />
                    <asp:BoundField DataField="programme_name" HeaderText="Programme" />

                    <asp:TemplateField HeaderText="Coursework">
                        <ItemTemplate>
                            <asp:TextBox ID="txtCoursework" runat="server"
                                CssClass="form-control"
                                Text='<%# Eval("coursework_marks", "{0:0.00}") %>' />
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Final Exam">
                        <ItemTemplate>
                            <asp:TextBox ID="txtFinal" runat="server"
                                CssClass="form-control"
                                Text='<%# Eval("final_exam_marks", "{0:0.00}") %>' />
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:BoundField DataField="total_marks" HeaderText="Total" DataFormatString="{0:0.00}" />
                    <asp:BoundField DataField="grade" HeaderText="Grade" />
                    <asp:BoundField DataField="grade_point" HeaderText="Point" DataFormatString="{0:0.00}" />

                    <asp:TemplateField HeaderText="Risk">
                        <ItemTemplate>
                            <span class='<%# Convert.ToDecimal(Eval("total_marks")) < 50 ? "risk-high" : Convert.ToDecimal(Eval("total_marks")) < 60 ? "risk-medium" : "risk-low" %>'>
                                <%# Convert.ToDecimal(Eval("total_marks")) < 50 ? "HIGH" : Convert.ToDecimal(Eval("total_marks")) < 60 ? "MEDIUM" : "LOW" %>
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