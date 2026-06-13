<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="AcademicTranscript.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.AcademicTranscript" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Academic Transcript</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>

    <style>
        /* Printable transcript must always remain black text on white paper */
        .transcript-paper {
            background: #ffffff !important;
            color: #111827 !important;
            border: 1px solid #d1d5db;
            border-radius: 10px;
            padding: 36px;
            box-shadow: 0 18px 45px rgba(15,23,42,.08);
        }

        .transcript-paper,
        .transcript-paper * {
            color: #111827 !important;
            text-shadow: none !important;
            visibility: visible !important;
            opacity: 1 !important;
        }

        .transcript-header {
            text-align: center;
            background: #ffffff !important;
            color: #111827 !important;
            border-bottom: 2px solid #111827 !important;
            padding-bottom: 16px;
            margin-bottom: 24px;
        }

        .transcript-header h3 {
            display: block !important;
            margin-bottom: 6px;
            color: #111827 !important;
            font-weight: 850;
            letter-spacing: .5px;
        }

        .transcript-header h5 {
            display: block !important;
            margin-bottom: 0;
            color: #111827 !important;
            font-weight: 700;
        }

        .info-table {
            background: #ffffff !important;
        }

        .info-table td,
        .info-table strong {
            color: #111827 !important;
            padding: 6px 12px;
            font-size: 14px;
        }

        .semester-title {
            background: #e5e7eb !important;
            color: #111827 !important;
            padding: 10px 14px;
            font-weight: 800;
            margin-top: 24px;
            border: 1px solid #d1d5db;
        }

        .transcript-paper .table,
        .transcript-paper .table th,
        .transcript-paper .table td {
            background: #ffffff !important;
            color: #111827 !important;
            border-color: #d1d5db !important;
        }

        .transcript-paper .table th {
            font-weight: 700;
        }

        .signature-box {
            margin-top: 45px;
            display: flex;
            justify-content: space-between;
            gap: 40px;
            background: #ffffff !important;
        }

        .signature-box,
        .signature-box p {
            color: #111827 !important;
        }

        /* Force title, subtitle and all printable details to stay visible in dark mode */
        [data-theme="dark"] .transcript-paper,
        body.dark-mode .transcript-paper {
            background: #ffffff !important;
            color: #111827 !important;
        }

        [data-theme="dark"] .transcript-paper *,
        body.dark-mode .transcript-paper * {
            color: #111827 !important;
            text-shadow: none !important;
            visibility: visible !important;
            opacity: 1 !important;
        }

        [data-theme="dark"] .transcript-paper .transcript-header,
        body.dark-mode .transcript-paper .transcript-header {
            background: #ffffff !important;
            border-bottom: 2px solid #111827 !important;
        }

        [data-theme="dark"] .transcript-paper .transcript-header h3,
        [data-theme="dark"] .transcript-paper .transcript-header h5,
        body.dark-mode .transcript-paper .transcript-header h3,
        body.dark-mode .transcript-paper .transcript-header h5 {
            display: block !important;
            color: #111827 !important;
            visibility: visible !important;
            opacity: 1 !important;
        }

        [data-theme="dark"] .transcript-paper .semester-title,
        body.dark-mode .transcript-paper .semester-title {
            background: #e5e7eb !important;
            color: #111827 !important;
            border-color: #d1d5db !important;
        }

        [data-theme="dark"] .transcript-paper .table,
        [data-theme="dark"] .transcript-paper .table th,
        [data-theme="dark"] .transcript-paper .table td,
        body.dark-mode .transcript-paper .table,
        body.dark-mode .transcript-paper .table th,
        body.dark-mode .transcript-paper .table td {
            background: #ffffff !important;
            color: #111827 !important;
            border-color: #d1d5db !important;
        }

        @media print {
            .no-print,
            .topbar,
            .sidebar,
            .hero-card {
                display: none !important;
            }

            body,
            body.dark-mode,
            [data-theme="dark"] body {
                background: #ffffff !important;
            }

            .col-md-10 {
                width: 100% !important;
                max-width: 100% !important;
                flex: 0 0 100% !important;
                padding: 0 !important;
            }

            .container-fluid {
                width: 100% !important;
                max-width: 100% !important;
                padding: 0 !important;
                margin: 0 !important;
            }

            .transcript-paper {
                border: none !important;
                box-shadow: none !important;
                border-radius: 0 !important;
                padding: 20px !important;
                background: #ffffff !important;
                color: #111827 !important;
            }

            .transcript-paper,
            .transcript-paper * {
                color: #111827 !important;
                visibility: visible !important;
                opacity: 1 !important;
            }
        }
    </style>

    <script>
        function PrintTranscript() {
            window.print();
        }
    </script>
</head>

<body>
<form id="form1" runat="server">

    <nav class="navbar topbar px-4 py-3 no-print">
        <span class="navbar-brand fw-bold text-dark">
            <span class="blue-dot"></span>SIMS Student Portal
        </span>

        <div class="d-flex gap-2">
            <a href="StudentDashboard.aspx" class="btn btn-ios-light btn-sm">
                <i class="bi bi-grid-1x2-fill me-1"></i>
                Dashboard
            </a>

            <asp:Button ID="btnLogout" runat="server"
                Text="Logout"
                CssClass="btn btn-ios-light btn-sm"
                OnClick="btnLogout_Click" />
        </div>
    </nav>

    <div class="container-fluid dashboard-shell">
        <div class="row">

            <div class="col-md-2 sidebar p-3 no-print">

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

                <a href="AcademicTranscript.aspx" class="active">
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

                <div class="glass-card hero-card mb-4 no-print">
                    <span class="pill">
                        <i class="bi bi-file-earmark-richtext-fill me-1"></i>
                        Official Transcript
                    </span>

                    <h2 class="fw-bold mt-3 mb-1">
                        Academic Transcript
                    </h2>

                    <p class="text-muted mb-0">
                        View and print your official academic record based on published results only.
                    </p>
                </div>

                <div class="glass-card glass-panel p-4 mb-4 no-print">

                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">

                        <div>
                            <h5 class="fw-bold mb-1">
                                <i class="bi bi-shield-check me-2 text-primary"></i>
                                Transcript Validation
                            </h5>

                            <p class="mini-help mb-0">
                                This transcript is generated only for the logged-in student account.
                            </p>
                        </div>

                        <div class="d-flex gap-2">
                            <asp:Button ID="btnRefresh" runat="server"
                                Text="Refresh"
                                CssClass="btn btn-ios-light"
                                OnClick="btnRefresh_Click" />

                            <asp:Button ID="btnPrint" runat="server"
                                Text="Print Transcript"
                                CssClass="btn btn-ios-primary"
                                OnClientClick="PrintTranscript(); return false;" />
                        </div>

                    </div>

                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="d-block text-center fw-bold mb-3 no-print" />

                <div class="transcript-paper">

                    <div class="transcript-header">
                        <h3 class="mb-1">STUDENT INFORMATION MANAGEMENT SYSTEM</h3>
                        <h5 class="mb-0">OFFICIAL ACADEMIC TRANSCRIPT</h5>
                    </div>

                    <table class="info-table w-100 mb-4">
                        <tr>
                            <td><strong>Student Name</strong></td>
                            <td>: <asp:Label ID="lblStudentName" runat="server" Text="-" /></td>
                            <td><strong>Matric Number</strong></td>
                            <td>: <asp:Label ID="lblMatric" runat="server" Text="-" /></td>
                        </tr>

                        <tr>
                            <td><strong>Programme</strong></td>
                            <td>: <asp:Label ID="lblProgramme" runat="server" Text="-" /></td>
                            <td><strong>Department</strong></td>
                            <td>: <asp:Label ID="lblDepartment" runat="server" Text="-" /></td>
                        </tr>

                        <tr>
                            <td><strong>Status</strong></td>
                            <td>: <asp:Label ID="lblStatus" runat="server" Text="-" /></td>
                            <td><strong>Academic Standing</strong></td>
                            <td>: <asp:Label ID="lblStanding" runat="server" Text="-" /></td>
                        </tr>

                        <tr>
                            <td><strong>CGPA</strong></td>
                            <td>: <asp:Label ID="lblCGPA" runat="server" Text="0.00" /></td>
                            <td><strong>Generated Date</strong></td>
                            <td>: <asp:Label ID="lblGeneratedDate" runat="server" Text="-" /></td>
                        </tr>
                    </table>

                    <asp:PlaceHolder ID="phTranscript" runat="server" />

                    <div class="mt-4">
                        <table class="table table-bordered">
                            <tr>
                                <th>Total Credits Earned</th>
                                <td><asp:Label ID="lblCreditsEarned" runat="server" Text="0" /></td>

                                <th>Cumulative CGPA</th>
                                <td><asp:Label ID="lblFinalCGPA" runat="server" Text="0.00" /></td>
                            </tr>
                        </table>
                    </div>

                    <div class="signature-box">
                        <div>
                            <p>Prepared By:</p>
                            <br />
                            <p>______________________________</p>
                            <p>Academic Office</p>
                        </div>

                        <div>
                            <p>Verified By:</p>
                            <br />
                            <p>______________________________</p>
                            <p>Head of Programme</p>
                        </div>
                    </div>

                </div>

            </div>

        </div>
    </div>

</form>
</body>
</html>