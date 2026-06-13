<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="PerformanceReport.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.PerformanceReport" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Performance Report</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>


    <style>
        .health-score-circle {
            width: 190px;
            height: 190px;
            border-radius: 50%;
            margin: auto;
            display: flex;
            align-items: center;
            justify-content: center;
            background:
                radial-gradient(circle, rgba(255,255,255,.75), rgba(37,99,235,.12)),
                linear-gradient(135deg, rgba(37,99,235,.22), rgba(34,211,238,.18));
            border: 1px solid rgba(255,255,255,.65);
            box-shadow:
                0 18px 45px rgba(37,99,235,.15),
                inset 0 1px 0 rgba(255,255,255,.85);
        }

        .health-score-value {
            font-size: 42px;
            font-weight: 900;
            color: #1e3a8a;
        }

        .progress-liquid {
            height: 16px;
            border-radius: 999px;
            background: rgba(148,163,184,.22);
            overflow: hidden;
        }

        .progress-liquid-fill {
            height: 100%;
            border-radius: 999px;
            background: linear-gradient(135deg, rgba(37,99,235,.85), rgba(34,211,238,.75));
        }

        .recommendation-box {
            border-radius: 24px;
            padding: 18px;
            background: rgba(37,99,235,.08);
            border: 1px solid rgba(37,99,235,.18);
            color: #1e3a8a;
            font-weight: 600;
        }

        .risk-low {
            color: #166534;
            font-weight: 900;
        }

        .risk-medium {
            color: #92400e;
            font-weight: 900;
        }

        .risk-high {
            color: #991b1b;
            font-weight: 900;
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

                <a href="MyResults.aspx">
                    <i class="bi bi-award-fill me-2"></i>My Results
                </a>

                <a href="AcademicTranscript.aspx">
                    <i class="bi bi-file-earmark-text-fill me-2"></i>Transcript
                </a>

                <a href="PerfomanceReport.aspx" class="active">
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
                        <i class="bi bi-activity me-1"></i>
                        Academic Analytics
                    </span>

                    <h2 class="fw-bold mt-3 mb-1">
                        Performance Report
                    </h2>

                    <p class="text-muted mb-0">
                        Academic health, risk level, attendance strength, GPA progress and smart recommendations.
                    </p>
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="d-block text-center fw-bold mb-3" />

                <div class="row g-4 mb-4">

                    <div class="col-lg-4">
                        <div class="glass-panel p-4 h-100 text-center">

                            <h5 class="fw-bold mb-3">
                                <i class="bi bi-heart-pulse-fill me-2 text-primary"></i>
                                Academic Health Score
                            </h5>

                            <div class="health-score-circle">
                                <div>
                                    <div class="health-score-value">
                                        <asp:Label ID="lblHealthScore" runat="server" Text="0" />%
                                    </div>
                                    <div class="mini-help">Overall score</div>
                                </div>
                            </div>

                            <h4 class="mt-4">
                                <asp:Label ID="lblHealthStatus" runat="server" Text="No Data" />
                            </h4>

                        </div>
                    </div>

                    <div class="col-lg-8">

                        <div class="row g-4">

                            <div class="col-md-4">
                                <div class="metric-card">
                                    <div class="metric-icon">
                                        <i class="bi bi-mortarboard-fill"></i>
                                    </div>

                                    <div class="metric-title">CGPA</div>

                                    <div class="metric-value">
                                        <asp:Label ID="lblCGPA" runat="server" Text="0.00" />
                                    </div>

                                    <div class="metric-note">50% weight in health score.</div>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="metric-card">
                                    <div class="metric-icon">
                                        <i class="bi bi-calendar2-check-fill"></i>
                                    </div>

                                    <div class="metric-title">Attendance</div>

                                    <div class="metric-value">
                                        <asp:Label ID="lblAttendance" runat="server" Text="0%" />
                                    </div>

                                    <div class="metric-note">30% weight in health score.</div>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="metric-card">
                                    <div class="metric-icon">
                                        <i class="bi bi-check2-circle"></i>
                                    </div>

                                    <div class="metric-title">Pass Rate</div>

                                    <div class="metric-value">
                                        <asp:Label ID="lblPassRate" runat="server" Text="0%" />
                                    </div>

                                    <div class="metric-note">20% weight in health score.</div>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="metric-card">
                                    <div class="metric-icon">
                                        <i class="bi bi-lightning-charge-fill"></i>
                                    </div>

                                    <div class="metric-title">Credits Earned</div>

                                    <div class="metric-value">
                                        <asp:Label ID="lblCreditsEarned" runat="server" Text="0" />
                                    </div>

                                    <div class="metric-note">Passed subject credits.</div>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="metric-card">
                                    <div class="metric-icon">
                                        <i class="bi bi-x-octagon-fill"></i>
                                    </div>

                                    <div class="metric-title">Failed Subjects</div>

                                    <div class="metric-value">
                                        <asp:Label ID="lblFailedSubjects" runat="server" Text="0" />
                                    </div>

                                    <div class="metric-note">Academic risk indicator.</div>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="metric-card">
                                    <div class="metric-icon">
                                        <i class="bi bi-exclamation-triangle-fill"></i>
                                    </div>

                                    <div class="metric-title">Risk Level</div>

                                    <div class="metric-value" style="font-size:26px;">
                                        <asp:Label ID="lblRiskLevel" runat="server" Text="Low" />
                                    </div>

                                    <div class="metric-note">Based on CGPA, attendance and failures.</div>
                                </div>
                            </div>

                        </div>

                    </div>

                </div>

                <div class="row g-4 mb-4">

                    <div class="col-lg-6">
                        <div class="glass-panel p-4 h-100">

                            <h5 class="fw-bold mb-3">
                                <i class="bi bi-graph-up-arrow me-2 text-primary"></i>
                                Graduation Progress
                            </h5>

                            <div class="d-flex justify-content-between fw-bold mb-2">
                                <span>Credits Earned</span>
                                <span>
                                    <asp:Label ID="lblGraduationProgress" runat="server" Text="0" />%
                                </span>
                            </div>

                            <div class="progress-liquid">
                                <asp:Panel ID="pnlGraduationProgress" runat="server"
                                    CssClass="progress-liquid-fill"
                                    Style="width:0%;">
                                </asp:Panel>
                            </div>

                            <p class="mini-help mt-3 mb-0">
                                Progress is calculated from credits earned against 120 required credits.
                            </p>

                        </div>
                    </div>

                    <div class="col-lg-6">
                        <div class="glass-panel p-4 h-100">

                            <h5 class="fw-bold mb-3">
                                <i class="bi bi-stars me-2 text-primary"></i>
                                Smart Academic Recommendation
                            </h5>

                            <div class="recommendation-box">
                                <asp:Label ID="lblRecommendation" runat="server" Text="No recommendation available yet." />
                            </div>

                        </div>
                    </div>

                </div>

                <div class="row g-4 mb-4">

                    <div class="col-lg-6">
                        <div class="glass-panel p-4 h-100">

                            <h5 class="fw-bold mb-3">
                                <i class="bi bi-trophy-fill me-2 text-primary"></i>
                                Strongest Subject
                            </h5>

                            <h3 class="fw-bold">
                                <asp:Label ID="lblStrongestSubject" runat="server" Text="No Data" />
                            </h3>

                            <p class="mini-help">
                                Based on highest total marks from published results.
                            </p>

                        </div>
                    </div>

                    <div class="col-lg-6">
                        <div class="glass-panel p-4 h-100">

                            <h5 class="fw-bold mb-3">
                                <i class="bi bi-search-heart-fill me-2 text-primary"></i>
                                Weakest Subject
                            </h5>

                            <h3 class="fw-bold">
                                <asp:Label ID="lblWeakestSubject" runat="server" Text="No Data" />
                            </h3>

                            <p class="mini-help">
                                Based on lowest total marks from published results.
                            </p>

                        </div>
                    </div>

                </div>

                <div class="glass-panel p-4">

                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-clock-history me-2 text-primary"></i>
                        Academic Warning History
                    </h5>

                    <p class="mini-help">
                        Warning records generated by attendance, CGPA and performance rules.
                    </p>

                    <div class="table-responsive">
                        <asp:GridView ID="gvWarnings" runat="server"
                            CssClass="table table-bordered table-hover"
                            AutoGenerateColumns="False"
                            GridLines="None">

                            <Columns>
                                <asp:BoundField DataField="warning_type" HeaderText="Type" />
                                <asp:BoundField DataField="warning_message" HeaderText="Message" />
                                <asp:BoundField DataField="cgpa" HeaderText="CGPA" DataFormatString="{0:0.00}" />
                                <asp:BoundField DataField="attendance_percentage" HeaderText="Attendance %" DataFormatString="{0:0.00}" />
                                <asp:BoundField DataField="status" HeaderText="Status" />
                                <asp:BoundField DataField="created_at" HeaderText="Created At" DataFormatString="{0:yyyy-MM-dd}" />
                            </Columns>

                            <EmptyDataTemplate>
                                <div class="text-center text-muted p-3">
                                    No academic warning records found.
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