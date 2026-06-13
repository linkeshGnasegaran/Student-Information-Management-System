<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="AIAssistant.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.AIAssistant" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>SIMS AI Assistant</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>
    <style>
        .ai-shell {
            max-width: 1100px;
            margin: auto;
        }

        .chat-area {
            height: 560px;
            overflow-y: auto;
            padding: 22px;
            border-radius: 28px;
            background: rgba(255,255,255,.20);
            border: 1px solid rgba(255,255,255,.45);
            backdrop-filter: blur(30px);
        }

        .msg {
            max-width: 75%;
            padding: 14px 18px;
            margin-bottom: 14px;
            border-radius: 22px;
            font-weight: 600;
            line-height: 1.5;
        }

        .user-msg {
            margin-left: auto;
            background: linear-gradient(135deg,#2563eb,#22d3ee);
            color: white;
            border-bottom-right-radius: 6px;
        }

        .bot-msg {
            margin-right: auto;
            background: rgba(255,255,255,.55);
            color: #0f172a;
            border-bottom-left-radius: 6px;
        }

        .quick-chip {
            border-radius: 999px;
            padding: 8px 14px;
            background: rgba(37,99,235,.10);
            border: 1px solid rgba(37,99,235,.20);
            color: #2563eb;
            font-weight: 700;
            margin: 4px;
            cursor: pointer;
            display: inline-block;
        }

        .quick-chip:hover {
            background: rgba(37,99,235,.22);
            transform: translateY(-2px);
        }
    </style>

    <script>
        function askQuick(text) {
            document.getElementById('<%= txtQuestion.ClientID %>').value = text;
            document.getElementById('<%= btnAsk.ClientID %>').click();
        }
    </script>
</head>

<body>
<form id="form1" runat="server">

<nav class="navbar topbar px-4 py-3">
    <span class="navbar-brand fw-bold text-dark">
        <span class="blue-dot"></span>SIMS Student Portal
    </span>

    <div class="d-flex gap-2">
        <a href="StudentDashboard.aspx" class="btn btn-ios-light btn-sm">Dashboard</a>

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
                    <i class="bi bi-robot me-1"></i>
                    Hybrid Academic AI
                </span>

                <h2 class="fw-bold mt-3 mb-1">SIMS AI Assistant</h2>

                <p class="text-muted mb-0">
                    Ask about CGPA, attendance, fees, courses, results, transcript, academic risk and university guidance.
                </p>
            </div>

            <div class="ai-shell">

                <div class="glass-panel p-4 mb-4">

                    <h5 class="fw-bold mb-3">
                        <i class="bi bi-lightning-charge-fill me-2 text-primary"></i>
                        Quick Questions
                    </h5>

                    <span class="quick-chip" onclick="askQuick('What is my CGPA?')">What is my CGPA?</span>
                    <span class="quick-chip" onclick="askQuick('What is my attendance?')">Attendance</span>
                    <span class="quick-chip" onclick="askQuick('Do I have outstanding fees?')">Fee Balance</span>
                    <span class="quick-chip" onclick="askQuick('Am I at academic risk?')">Risk Status</span>
                    <span class="quick-chip" onclick="askQuick('How many courses am I taking?')">Current Courses</span>
                    <span class="quick-chip" onclick="askQuick('How many credits have I earned?')">Credits Earned</span>
                    <span class="quick-chip" onclick="askQuick('How do I register course?')">Course Registration Help</span>
                    <span class="quick-chip" onclick="askQuick('How do I print transcript?')">Transcript Help</span>

                </div>

                <div class="chat-area mb-4">
                    <asp:Literal ID="litChat" runat="server" />
                </div>

                <div class="glass-panel p-4">

                    <div class="row g-3">

                        <div class="col-md-10">
                            <asp:TextBox ID="txtQuestion" runat="server"
                                CssClass="form-control"
                                placeholder="Ask SIMS AI something..."
                                autocomplete="off" />
                        </div>

                        <div class="col-md-2">
                            <asp:Button ID="btnAsk" runat="server"
                                Text="Ask"
                                CssClass="btn btn-ios-primary w-100"
                                OnClick="btnAsk_Click" />
                        </div>

                    </div>

                    <asp:Label ID="lblMessage" runat="server"
                        CssClass="d-block text-center fw-bold mt-3" />

                </div>

            </div>

        </div>

    </div>
</div>

</form>
</body>
</html>