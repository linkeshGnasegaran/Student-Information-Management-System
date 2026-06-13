<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="MyAttendance.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.MyAttendance" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>My Attendance</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>

</head>

<body>
<form id="form1" runat="server">

    <nav class="navbar topbar px-4 py-3">
        <span class="navbar-brand fw-bold text-dark">
            <span class="blue-dot"></span>SIMS Student Portal
        </span>

        <div class="d-flex gap-2">
            <asp:Button ID="btnDashboard" runat="server"
                Text="Dashboard"
                CssClass="btn btn-ios-light btn-sm"
                OnClick="btnDashboard_Click" />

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

                <a href="MyAttendance.aspx" class="active">
                    <i class="bi bi-calendar2-check-fill me-2"></i>My Attendance
                </a>

                <a href="MyResults.aspx">
                    <i class="bi bi-award-fill me-2"></i>My Results
                </a>

                <a href="AcademicTranscript.aspx">
                    <i class="bi bi-file-earmark-text-fill me-2"></i>Transcript
                </a>

                <a href="PerformanceReport.aspx">
                    <i class="bi bi-graph-up-arrow me-2"></i>Performance
                </a>

                <div class="section-title">Services</div>

                <a href="FeeStatement.aspx">
                    <i class="bi bi-credit-card-fill me-2"></i>Fee Statement
                </a>

                <a href="Notifications.aspx">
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
                        <i class="bi bi-calendar2-check-fill me-1"></i>
                        Attendance Monitor
                    </span>

                    <h2 class="fw-bold mt-3 mb-1">My Attendance</h2>

                    <p class="text-muted mb-0">
                        Track your attendance percentage, subject-wise records, and academic risk status.
                    </p>
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="d-block text-center fw-bold mb-3" />

                <asp:Panel ID="pnlWarning" runat="server"
                    CssClass="glass-panel warning-panel p-3 mb-4 fw-bold"
                    Visible="false">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>
                    Attendance Warning: Your attendance is below 75%. Please contact your lecturer or HOP.
                </asp:Panel>

                <asp:Panel ID="pnlGood" runat="server"
                    CssClass="glass-panel good-panel p-3 mb-4 fw-bold"
                    Visible="false">
                    <i class="bi bi-check-circle-fill me-2"></i>
                    Attendance Standing: Good. Keep maintaining your attendance.
                </asp:Panel>

                <div class="row g-4 mb-4">

                    <div class="col-md-3">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-percent"></i>
                            </div>

                            <div class="metric-title">Overall Attendance</div>

                            <div class="metric-value">
                                <asp:Label ID="lblOverallAttendance" runat="server" Text="0%" />
                            </div>

                            <div class="metric-note">Across all enrolled courses.</div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-check-circle-fill"></i>
                            </div>

                            <div class="metric-title">Present Classes</div>

                            <div class="metric-value">
                                <asp:Label ID="lblPresent" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">Total present records.</div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-x-circle-fill"></i>
                            </div>

                            <div class="metric-title">Absent Classes</div>

                            <div class="metric-value">
                                <asp:Label ID="lblAbsent" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">Total absent records.</div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-book-fill"></i>
                            </div>

                            <div class="metric-title">Courses Tracked</div>

                            <div class="metric-value">
                                <asp:Label ID="lblCourses" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">Courses with attendance.</div>
                        </div>
                    </div>

                </div>

                <div class="glass-panel p-4 mb-4">

                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-3">
                        <div>
                            <h5 class="fw-bold mb-1">
                                <i class="bi bi-filter-circle-fill me-2 text-primary"></i>
                                Attendance Filter
                            </h5>

                            <p class="mini-help mb-0">
                                Filter your attendance records by course and date range.
                            </p>
                        </div>

                        <asp:Button ID="btnReset" runat="server"
                            Text="Reset"
                            CssClass="btn btn-ios-light"
                            OnClick="btnReset_Click" />
                    </div>

                    <div class="row g-3">

                        <div class="col-md-4">
                            <label class="form-label">Course</label>
                            <asp:DropDownList ID="ddlCourse" runat="server"
                                CssClass="form-select">
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-3">
                            <label class="form-label">From Date</label>
                            <asp:TextBox ID="txtFromDate" runat="server"
                                CssClass="form-control"
                                TextMode="Date" />
                        </div>

                        <div class="col-md-3">
                            <label class="form-label">To Date</label>
                            <asp:TextBox ID="txtToDate" runat="server"
                                CssClass="form-control"
                                TextMode="Date" />
                        </div>

                        <div class="col-md-2 d-flex align-items-end">
                            <asp:Button ID="btnFilter" runat="server"
                                Text="Filter"
                                CssClass="btn btn-ios-primary w-100"
                                OnClick="btnFilter_Click" />
                        </div>

                    </div>

                </div>

                <div class="glass-panel p-4 mb-4">

                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-bar-chart-fill me-2 text-primary"></i>
                        Course Attendance Summary
                    </h5>

                    <p class="mini-help">
                        Subject-wise attendance percentage and risk indicator.
                    </p>

                    <div class="table-responsive">
                        <asp:GridView ID="gvSummary" runat="server"
                            CssClass="table table-bordered table-hover"
                            AutoGenerateColumns="False"
                            GridLines="None"
                            OnRowDataBound="gvSummary_RowDataBound">

                            <Columns>
                                <asp:BoundField DataField="course_code" HeaderText="Code" />
                                <asp:BoundField DataField="course_name" HeaderText="Course Name" />
                                <asp:BoundField DataField="total_classes" HeaderText="Total Classes" />
                                <asp:BoundField DataField="present_count" HeaderText="Present" />
                                <asp:BoundField DataField="absent_count" HeaderText="Absent" />
                                <asp:BoundField DataField="late_count" HeaderText="Late" />
                                <asp:BoundField DataField="attendance_percentage" HeaderText="Attendance %" DataFormatString="{0:0.00}%" />

                                <asp:TemplateField HeaderText="Status">
                                    <ItemTemplate>
                                        <asp:Label ID="lblStatusBadge" runat="server" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>

                            <EmptyDataTemplate>
                                <div class="text-center text-muted p-3">
                                    No attendance summary available.
                                </div>
                            </EmptyDataTemplate>

                        </asp:GridView>
                    </div>

                </div>

                <div class="glass-panel p-4">

                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-list-check me-2 text-primary"></i>
                        Detailed Attendance Records
                    </h5>

                    <p class="mini-help">
                        View each recorded class attendance entry.
                    </p>

                    <div class="table-responsive">
                        <asp:GridView ID="gvDetails" runat="server"
                            CssClass="table table-bordered table-hover"
                            AutoGenerateColumns="False"
                            GridLines="None">

                            <Columns>
                                <asp:BoundField DataField="class_date" HeaderText="Date" DataFormatString="{0:yyyy-MM-dd}" />
                                <asp:BoundField DataField="course_code" HeaderText="Code" />
                                <asp:BoundField DataField="course_name" HeaderText="Course Name" />
                                <asp:BoundField DataField="lecturer_name" HeaderText="Lecturer" />
                                <asp:BoundField DataField="status" HeaderText="Status" />
                                <asp:BoundField DataField="remarks" HeaderText="Remarks" />
                            </Columns>

                            <EmptyDataTemplate>
                                <div class="text-center text-muted p-3">
                                    No attendance records found.
                                </div>
                            </EmptyDataTemplate>

                        </asp:GridView>
                    </div>

                </div>

            </div>

        </div>
    </div>

</form>
</body>
</html>