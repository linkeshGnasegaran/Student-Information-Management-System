<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="Announcements.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.Announcements" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Announcements</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>


    <style>
        .announcement-card {
            background: rgba(255,255,255,.25);
            backdrop-filter: blur(30px);
            border: 1px solid rgba(255,255,255,.45);
            border-radius: 26px;
            padding: 24px;
            margin-bottom: 18px;
            transition: all .25s ease;
        }

        .announcement-card:hover {
            transform: translateY(-4px) scale(1.01);
            box-shadow: 0 18px 40px rgba(37,99,235,.13);
        }

        .announcement-icon {
            width: 58px;
            height: 58px;
            border-radius: 20px;
            background: linear-gradient(135deg,#2563eb,#22d3ee);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 26px;
        }

        .announcement-meta {
            font-size: 13px;
            color: #64748b;
            font-weight: 600;
        }

        .announcement-content {
            color: #334155;
            line-height: 1.6;
            margin-top: 12px;
        }

        .filter-box {
            background: rgba(255,255,255,.22);
            backdrop-filter: blur(30px);
            border: 1px solid rgba(255,255,255,.45);
            border-radius: 26px;
            padding: 24px;
            margin-bottom: 24px;
        }

        .priority-badge {
            background: rgba(245,158,11,.18);
            color: #92400e;
            padding: 5px 11px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 800;
        }

        .course-badge {
            background: rgba(37,99,235,.12);
            color: #2563eb;
            padding: 5px 11px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 800;
        }

        .empty-feed {
            background: rgba(255,255,255,.25);
            border-radius: 24px;
            padding: 38px;
            text-align: center;
            color: #64748b;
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
            <a href="StudentDashboard.aspx" class="btn btn-ios-light btn-sm">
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

                <a href="Announcements.aspx" class="active">
                    <i class="bi bi-megaphone-fill me-2"></i>Announcements
                </a>

                <a href="AIAssistant.aspx">
                    <i class="bi bi-robot me-2"></i>AI Assistant
                </a>

            </div>

            <div class="col-md-10 p-4">

                <div class="hero-card mb-4">
                    <span class="pill">
                        <i class="bi bi-megaphone-fill me-1"></i>
                        University News Feed
                    </span>

                    <h2 class="fw-bold mt-3 mb-1">
                        Announcements
                    </h2>

                    <p class="text-muted mb-0">
                        View HOP updates, lecturer announcements, course notices and university information.
                    </p>
                </div>

                <div class="row g-4 mb-4">

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-megaphone-fill"></i>
                            </div>

                            <div class="metric-title">Total Announcements</div>

                            <div class="metric-value">
                                <asp:Label ID="lblTotalAnnouncements" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">
                                Visible announcements.
                            </div>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-book-fill"></i>
                            </div>

                            <div class="metric-title">Course Notices</div>

                            <div class="metric-value">
                                <asp:Label ID="lblCourseAnnouncements" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">
                                Linked to your enrolled courses.
                            </div>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-building-fill"></i>
                            </div>

                            <div class="metric-title">General Notices</div>

                            <div class="metric-value">
                                <asp:Label ID="lblGeneralAnnouncements" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">
                                HOP / Academic Office notices.
                            </div>
                        </div>
                    </div>

                </div>

                <div class="filter-box">

                    <div class="row g-3 align-items-end">

                        <div class="col-md-4">
                            <label class="form-label">Search Announcement</label>

                            <asp:TextBox ID="txtSearch" runat="server"
                                CssClass="form-control"
                                placeholder="Search title or content..." />
                        </div>

                        <div class="col-md-4">
                            <label class="form-label">Announcement Type</label>

                            <asp:DropDownList ID="ddlType" runat="server"
                                CssClass="form-select">

                                <asp:ListItem Text="All Announcements" Value="" />
                                <asp:ListItem Text="General" Value="General" />
                                <asp:ListItem Text="Course Specific" Value="Course" />
                                <asp:ListItem Text="HOP / Admin" Value="HOP" />

                            </asp:DropDownList>
                        </div>

                        <div class="col-md-4">
                            <label class="form-label">My Course</label>

                            <asp:DropDownList ID="ddlCourse" runat="server"
                                CssClass="form-select">
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-2">
                            <asp:Button ID="btnSearch" runat="server"
                                Text="Search"
                                CssClass="btn btn-ios-primary w-100"
                                OnClick="btnSearch_Click" />
                        </div>

                        <div class="col-md-2">
                            <asp:Button ID="btnReset" runat="server"
                                Text="Reset"
                                CssClass="btn btn-ios-light w-100"
                                OnClick="btnReset_Click" />
                        </div>

                    </div>

                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="d-block text-center fw-bold mb-3">
                </asp:Label>

                <asp:Repeater ID="rptAnnouncements" runat="server">

                    <ItemTemplate>

                        <div class="announcement-card">

                            <div class="row g-3">

                                <div class="col-md-1">
                                    <div class="announcement-icon">
                                        <i class="bi bi-megaphone-fill"></i>
                                    </div>
                                </div>

                                <div class="col-md-11">

                                    <div class="d-flex justify-content-between flex-wrap gap-2">

                                        <div>
                                            <h5 class="fw-bold mb-1">
                                                <%# Eval("title") %>
                                            </h5>

                                            <div class="announcement-meta">
                                                <i class="bi bi-person-fill me-1"></i>
                                                Posted by <%# Eval("posted_by_name") %>
                                                |
                                                <i class="bi bi-clock me-1"></i>
                                                <%# Convert.ToDateTime(Eval("posted_at")).ToString("yyyy-MM-dd HH:mm") %>
                                            </div>
                                        </div>

                                        <div>
                                            <%# Eval("course_name").ToString() == "General" 
                                                ? "<span class='priority-badge'>General</span>" 
                                                : "<span class='course-badge'>" + Eval("course_name") + "</span>" %>
                                        </div>

                                    </div>

                                    <div class="announcement-content">
                                        <%# Eval("content") %>
                                    </div>

                                </div>

                            </div>

                        </div>

                    </ItemTemplate>

                    <FooterTemplate>
                        <asp:Panel ID="pnlEmpty" runat="server"
                            CssClass="empty-feed"
                            Visible='<%# rptAnnouncements.Items.Count == 0 %>'>

                            <i class="bi bi-megaphone fs-1 d-block mb-3"></i>
                            No announcements found.

                        </asp:Panel>
                    </FooterTemplate>

                </asp:Repeater>

            </div>

        </div>
    </div>

</form>
</body>
</html>