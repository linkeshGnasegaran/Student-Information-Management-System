<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="MyResults.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.MyResults" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>My Results</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>


    <style>
        .formula-box {
            border-radius: 22px;
            background: rgba(37,99,235,.08);
            border: 1px solid rgba(37,99,235,.18);
            padding: 18px;
            font-weight: 700;
            color: #1e3a8a;
        }

        .result-status-pass {
            background: rgba(22,163,74,.13);
            color: #166534;
            padding: 5px 10px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 700;
        }

        .result-status-fail {
            background: rgba(220,38,38,.13);
            color: #991b1b;
            padding: 5px 10px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 700;
        }

        .result-status-warning {
            background: rgba(245,158,11,.15);
            color: #92400e;
            padding: 5px 10px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 700;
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

                <a href="MyAttendance.aspx">
                    <i class="bi bi-calendar2-check-fill me-2"></i>My Attendance
                </a>

                <a href="MyResults.aspx" class="active">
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
                        <i class="bi bi-award-fill me-1"></i>
                        Academic Results
                    </span>

                    <h2 class="fw-bold mt-3 mb-1">
                        My Results
                    </h2>

                    <p class="text-muted mb-0">
                        View semester results, GPA, CGPA, credit hours and academic standing.
                    </p>
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="d-block text-center fw-bold mb-3" />

                <asp:Panel ID="pnlWarning" runat="server"
                    CssClass="glass-panel warning-panel p-3 mb-4 fw-bold"
                    Visible="false">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>
                    Academic Warning: Your CGPA is below 2.00. Please meet your lecturer or HOP.
                </asp:Panel>

                <asp:Panel ID="pnlDeanList" runat="server"
                    CssClass="glass-panel good-panel p-3 mb-4 fw-bold"
                    Visible="false">
                    <i class="bi bi-trophy-fill me-2"></i>
                    Dean List Standing: Excellent academic performance.
                </asp:Panel>

                <div class="row g-4 mb-4">

                    <div class="col-md-3">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-calculator-fill"></i>
                            </div>

                            <div class="metric-title">Selected GPA</div>

                            <div class="metric-value">
                                <asp:Label ID="lblGPA" runat="server" Text="0.00" />
                            </div>

                            <div class="metric-note">Based on selected semester filter.</div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-mortarboard-fill"></i>
                            </div>

                            <div class="metric-title">Overall CGPA</div>

                            <div class="metric-value">
                                <asp:Label ID="lblCGPA" runat="server" Text="0.00" />
                            </div>

                            <div class="metric-note">Based on all completed results.</div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-lightning-charge-fill"></i>
                            </div>

                            <div class="metric-title">Credits Earned</div>

                            <div class="metric-value">
                                <asp:Label ID="lblCreditsEarned" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">Passed subject credit hours.</div>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-x-octagon-fill"></i>
                            </div>

                            <div class="metric-title">Failed Subjects</div>

                            <div class="metric-value">
                                <asp:Label ID="lblFailedSubjects" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">Subjects with grade F.</div>
                        </div>
                    </div>

                </div>

                <div class="glass-panel p-4 mb-4">

                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-3">
                        <div>
                            <h5 class="fw-bold mb-1">
                                <i class="bi bi-filter-circle-fill me-2 text-primary"></i>
                                Result Filter
                            </h5>

                            <p class="mini-help mb-0">
                                Filter your results by academic year and semester.
                            </p>
                        </div>

                        <asp:Button ID="btnPrint" runat="server"
                            Text="Print Result Slip"
                            CssClass="btn btn-ios-light"
                            OnClientClick="window.print(); return false;" />
                    </div>

                    <div class="row g-3">

                        <div class="col-md-4">
                            <label class="form-label">Academic Year</label>
                            <asp:DropDownList ID="ddlAcademicYear" runat="server"
                                CssClass="form-select">
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-4">
                            <label class="form-label">Semester</label>
                            <asp:DropDownList ID="ddlSemester" runat="server"
                                CssClass="form-select">
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-2 d-flex align-items-end">
                            <asp:Button ID="btnSearch" runat="server"
                                Text="Search"
                                CssClass="btn btn-ios-primary w-100"
                                OnClick="btnSearch_Click" />
                        </div>

                        <div class="col-md-2 d-flex align-items-end">
                            <asp:Button ID="btnReset" runat="server"
                                Text="Reset"
                                CssClass="btn btn-ios-light w-100"
                                OnClick="btnReset_Click" />
                        </div>

                    </div>

                </div>

                <div class="row g-4 mb-4">

                    <div class="col-lg-6">
                        <div class="glass-panel p-4 h-100">
                            <h5 class="fw-bold mb-3">
                                <i class="bi bi-function me-2 text-primary"></i>
                                GPA Formula
                            </h5>

                            <div class="formula-box">
                                GPA = Σ(Grade Point × Credit Hours) / Σ(Credit Hours)
                            </div>

                            <p class="mini-help mt-3 mb-0">
                                This follows the whiteboard format: each subject grade point is multiplied by its credit hours.
                            </p>
                        </div>
                    </div>

                    <div class="col-lg-6">
                        <div class="glass-panel p-4 h-100">
                            <h5 class="fw-bold mb-3">
                                <i class="bi bi-bar-chart-line-fill me-2 text-primary"></i>
                                Academic Standing
                            </h5>

                            <h3 class="fw-bold">
                                <asp:Label ID="lblStanding" runat="server" Text="No Result" />
                            </h3>

                            <p class="mini-help mb-0">
                                Dean List: CGPA 3.50 and above. Good Standing: CGPA 2.00 and above. Warning: below 2.00.
                            </p>
                        </div>
                    </div>

                </div>

                <div class="glass-panel p-4 mb-4">

                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-table me-2 text-primary"></i>
                        Semester Result Slip
                    </h5>

                    <p class="mini-help">
                        Shows coursework, final marks, total marks, grade and grade point.
                    </p>

                    <div class="table-responsive">
                        <asp:GridView ID="gvResults" runat="server"
                            CssClass="table table-bordered table-hover"
                            AutoGenerateColumns="False"
                            GridLines="None"
                            OnRowDataBound="gvResults_RowDataBound">

                            <Columns>
                                <asp:BoundField DataField="academic_year" HeaderText="Academic Year" />
                                <asp:BoundField DataField="semester" HeaderText="Semester" />
                                <asp:BoundField DataField="course_code" HeaderText="Code" />
                                <asp:BoundField DataField="course_name" HeaderText="Course Name" />
                                <asp:BoundField DataField="credit_hours" HeaderText="Credits" />
                                <asp:BoundField DataField="coursework_marks" HeaderText="Coursework" DataFormatString="{0:0.00}" />
                                <asp:BoundField DataField="final_exam_marks" HeaderText="Final Exam" DataFormatString="{0:0.00}" />
                                <asp:BoundField DataField="total_marks" HeaderText="Total" DataFormatString="{0:0.00}" />
                                <asp:BoundField DataField="grade" HeaderText="Grade" />
                                <asp:BoundField DataField="grade_point" HeaderText="Grade Point" DataFormatString="{0:0.00}" />

                                <asp:TemplateField HeaderText="Status">
                                    <ItemTemplate>
                                        <asp:Label ID="lblResultStatus" runat="server" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>

                            <EmptyDataTemplate>
                                <div class="text-center text-muted p-3">
                                    No published results found.
                                </div>
                            </EmptyDataTemplate>

                        </asp:GridView>
                    </div>

                </div>

                <div class="glass-panel p-4">

                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-calculator-fill me-2 text-primary"></i>
                        GPA Breakdown
                    </h5>

                    <p class="mini-help">
                        Grade Point × Credit Hours calculation for selected results.
                    </p>

                    <div class="table-responsive">
                        <asp:GridView ID="gvBreakdown" runat="server"
                            CssClass="table table-bordered table-hover"
                            AutoGenerateColumns="False"
                            GridLines="None">

                            <Columns>
                                <asp:BoundField DataField="course_code" HeaderText="Code" />
                                <asp:BoundField DataField="course_name" HeaderText="Course Name" />
                                <asp:BoundField DataField="credit_hours" HeaderText="Credit Hours" />
                                <asp:BoundField DataField="grade_point" HeaderText="Grade Point" DataFormatString="{0:0.00}" />
                                <asp:BoundField DataField="quality_points" HeaderText="CH × GP" DataFormatString="{0:0.00}" />
                            </Columns>

                            <EmptyDataTemplate>
                                <div class="text-center text-muted p-3">
                                    No GPA breakdown available.
                                </div>
                            </EmptyDataTemplate>

                        </asp:GridView>
                    </div>

                    <div class="mt-3 fw-bold">
                        Total Quality Points:
                        <asp:Label ID="lblTotalQualityPoints" runat="server" Text="0.00" />
                        |
                        Total Credit Hours:
                        <asp:Label ID="lblTotalCreditHours" runat="server" Text="0" />
                    </div>

                </div>

            </div>

        </div>
    </div>

</form>
</body>
</html>