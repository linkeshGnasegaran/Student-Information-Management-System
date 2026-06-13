<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="Announcements.aspx.cs"
    Inherits="Student_Information_Management_System.LECTURER.Announcements" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Lecturer Announcements</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>
  

    <style>
        .composer-box, .filter-box {
            background: rgba(255,255,255,.22);
            backdrop-filter: blur(30px);
            border: 1px solid rgba(255,255,255,.45);
            border-radius: 28px;
            padding: 26px;
            margin-bottom: 24px;
        }

        .announcement-card {
            background: rgba(255,255,255,.25);
            backdrop-filter: blur(30px);
            border: 1px solid rgba(255,255,255,.45);
            border-radius: 26px;
            padding: 24px;
            margin-bottom: 18px;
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

        .badge-soft {
            padding: 5px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 800;
        }

        .badge-course {
            background: rgba(37,99,235,.12);
            color: #2563eb;
        }

        .badge-active {
            background: rgba(34,197,94,.15);
            color: #15803d;
        }

        .badge-inactive {
            background: rgba(239,68,68,.15);
            color: #b91c1c;
        }

        .badge-urgent {
            background: rgba(239,68,68,.15);
            color: #b91c1c;
        }

        .badge-important {
            background: rgba(245,158,11,.18);
            color: #92400e;
        }

        .badge-edited {
            background: rgba(100,116,139,.14);
            color: #475569;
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
    </style>
</head>

<body>
<form id="form1" runat="server">

    <asp:HiddenField ID="hfAnnouncementID" runat="server" />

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

    <div class="container-fluid dashboard-shell">
        <div class="row">

            <div class="col-md-2 sidebar p-3">
                <div class="section-title">Lecturer</div>

                <a href="LecturerDashboard.aspx"><i class="bi bi-grid-1x2-fill me-2"></i>Dashboard</a>
                <a href="MyProfile.aspx"><i class="bi bi-person-circle me-2"></i>My Profile</a>
                <a href="MyCourses.aspx"><i class="bi bi-book-fill me-2"></i>My Courses</a>
                <a href="CourseStudents.aspx"><i class="bi bi-people-fill me-2"></i>Course Students</a>

                <div class="section-title">Academic</div>

                <a href="Attendance.aspx"><i class="bi bi-calendar2-check-fill me-2"></i>Attendance</a>
                <a href="GradeManagement.aspx"><i class="bi bi-award-fill me-2"></i>Grade Management</a>
                <a href="CourseAnalytics.aspx"><i class="bi bi-bar-chart-fill me-2"></i>Course Analytics</a>
                <a href="RiskStudents.aspx"><i class="bi bi-exclamation-triangle-fill me-2"></i>Risk Students</a>

                <div class="section-title">Communication</div>

                <a href="Announcements.aspx" class="active"><i class="bi bi-megaphone-fill me-2"></i>Announcements</a>
                <a href="Messages.aspx"><i class="bi bi-envelope-fill me-2"></i>Messages</a>
                <a href="Notifications.aspx"><i class="bi bi-bell-fill me-2"></i>Notifications</a>
            </div>

            <div class="col-md-10 p-4">

                <div class="hero-card mb-4">
                    <span class="pill">
                        <i class="bi bi-megaphone-fill me-1"></i>
                        Lecturer Communication
                    </span>

                    <h2 class="fw-bold mt-3 mb-1">Course Announcements</h2>

                    <p class="text-muted mb-0">
                        Create, update, activate, deactivate and manage announcements.
                    </p>
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="d-block text-center fw-bold mb-3" />

                <div class="row g-4 mb-4">
                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon"><i class="bi bi-megaphone-fill"></i></div>
                            <div class="metric-title">My Announcements</div>
                            <div class="metric-value">
                                <asp:Label ID="lblTotalAnnouncements" runat="server" Text="0" />
                            </div>
                            <div class="metric-note">All announcements posted by you.</div>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon"><i class="bi bi-book-fill"></i></div>
                            <div class="metric-title">Assigned Courses</div>
                            <div class="metric-value">
                                <asp:Label ID="lblAssignedCourses" runat="server" Text="0" />
                            </div>
                            <div class="metric-note">Courses you can announce to.</div>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon"><i class="bi bi-eye-fill"></i></div>
                            <div class="metric-title">Active Notices</div>
                            <div class="metric-value">
                                <asp:Label ID="lblActiveAnnouncements" runat="server" Text="0" />
                            </div>
                            <div class="metric-note">Currently visible to students.</div>
                        </div>
                    </div>
                </div>

                <div class="composer-box">

                    <h5 class="fw-bold mb-3">
                        <i class="bi bi-pencil-square me-2 text-primary"></i>
                        Create / Update Announcement
                    </h5>

                    <div class="row g-3">

                        <div class="col-md-6">
                            <label class="form-label">Course</label>
                            <asp:DropDownList ID="ddlCourse" runat="server"
                                CssClass="form-select" />
                        </div>

                        <div class="col-md-3">
                            <label class="form-label">Priority</label>
                            <asp:DropDownList ID="ddlPriority" runat="server"
                                CssClass="form-select">
                                <asp:ListItem Text="Normal" Value="Normal" />
                                <asp:ListItem Text="Important" Value="Important" />
                                <asp:ListItem Text="Urgent" Value="Urgent" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-3">
                            <label class="form-label">Target</label>
                            <asp:DropDownList ID="ddlTargetRole" runat="server"
                                CssClass="form-select">
                                <asp:ListItem Text="Students" Value="STUDENT" />
                                <asp:ListItem Text="All" Value="ALL" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-12">
                            <label class="form-label">Title</label>
                            <asp:TextBox ID="txtTitle" runat="server"
                                CssClass="form-control"
                                MaxLength="200"
                                placeholder="Example: Assignment 1 Submission Deadline" />
                        </div>

                        <div class="col-md-12">
                            <label class="form-label">Announcement Content</label>
                            <asp:TextBox ID="txtContent" runat="server"
                                CssClass="form-control"
                                TextMode="MultiLine"
                                Rows="6"
                                placeholder="Write your announcement here..." />
                        </div>

                        <div class="col-md-12 d-flex gap-2">
                            <asp:Button ID="btnPost" runat="server"
                                Text="Post Announcement"
                                CssClass="btn btn-ios-primary"
                                OnClick="btnPost_Click" />

                            <asp:Button ID="btnUpdate" runat="server"
                                Text="Update Announcement"
                                CssClass="btn btn-ios-warning"
                                OnClick="btnUpdate_Click" />

                            <asp:Button ID="btnClear" runat="server"
                                Text="Clear"
                                CssClass="btn btn-ios-light"
                                OnClick="btnClear_Click" />
                        </div>
                    </div>
                </div>

                <div class="filter-box">
                    <div class="row g-3 align-items-end">

                        <div class="col-md-5">
                            <label class="form-label">Search Announcement</label>
                            <asp:TextBox ID="txtSearch" runat="server"
                                CssClass="form-control"
                                placeholder="Search title or content..." />
                        </div>

                        <div class="col-md-4">
                            <label class="form-label">Course Filter</label>
                            <asp:DropDownList ID="ddlFilterCourse" runat="server"
                                CssClass="form-select" />
                        </div>

                        <div class="col-md-3 d-flex gap-2">
                            <asp:Button ID="btnSearch" runat="server"
                                Text="Search"
                                CssClass="btn btn-ios-primary w-50"
                                OnClick="btnSearch_Click" />

                            <asp:Button ID="btnReset" runat="server"
                                Text="Reset"
                                CssClass="btn btn-ios-light w-50"
                                OnClick="btnReset_Click" />
                        </div>
                    </div>
                </div>

                <asp:Repeater ID="rptAnnouncements" runat="server"
                    OnItemCommand="rptAnnouncements_ItemCommand">

                    <ItemTemplate>
                        <div class="announcement-card">
                            <div class="row g-3">

                                <div class="col-md-1">
                                    <div class="announcement-icon">
                                        <i class="bi bi-megaphone-fill"></i>
                                    </div>
                                </div>

                                <div class="col-md-9">

                                    <div class="d-flex gap-2 flex-wrap mb-2">
                                        <span class="badge-soft badge-course">
                                            <%# Eval("course_name") %>
                                        </span>

                                        <%# Eval("priority").ToString() == "Urgent"
                                            ? "<span class='badge-soft badge-urgent'>Urgent</span>"
                                            : Eval("priority").ToString() == "Important"
                                            ? "<span class='badge-soft badge-important'>Important</span>"
                                            : "<span class='badge-soft badge-course'>Normal</span>" %>

                                        <%# Convert.ToBoolean(Eval("is_active"))
                                            ? "<span class='badge-soft badge-active'>Active</span>"
                                            : "<span class='badge-soft badge-inactive'>Inactive</span>" %>

                                        <%# Convert.ToBoolean(Eval("is_edited"))
                                            ? "<span class='badge-soft badge-edited'>Edited</span>"
                                            : "" %>
                                    </div>

                                    <%# Convert.ToBoolean(Eval("is_edited"))
                                        ? "<div class='announcement-meta mb-2'><i class='bi bi-pencil-square me-1'></i>This announcement was edited on "
                                          + Convert.ToDateTime(Eval("updated_at")).ToString("yyyy-MM-dd HH:mm")
                                          + "</div>"
                                        : "" %>

                                    <h5 class="fw-bold mb-1">
                                        <%# Eval("title") %>
                                    </h5>

                                    <div class="announcement-meta">
                                        <i class="bi bi-clock me-1"></i>
                                        Posted <%# Convert.ToDateTime(Eval("posted_at")).ToString("yyyy-MM-dd HH:mm") %>
                                    </div>

                                    <div class="announcement-content">
                                        <%# Eval("content") %>
                                    </div>
                                </div>

                                <div class="col-md-2 text-end">

                                    <asp:Button ID="btnEdit" runat="server"
                                        Text="Edit"
                                        CssClass="btn btn-ios-light btn-sm mb-2"
                                        CommandName="EditAnnouncement"
                                        CommandArgument='<%# Eval("announcement_id") %>' />

                                    <br />

                                    <asp:Button ID="btnDeactivate" runat="server"
                                        Text="Deactivate"
                                        CssClass="btn btn-ios-warning btn-sm mb-2"
                                        CommandName="Deactivate"
                                        CommandArgument='<%# Eval("announcement_id") %>'
                                        Visible='<%# Convert.ToBoolean(Eval("is_active")) %>' />

                                    <asp:Button ID="btnActivate" runat="server"
                                        Text="Activate"
                                        CssClass="btn btn-ios-success btn-sm mb-2"
                                        CommandName="Activate"
                                        CommandArgument='<%# Eval("announcement_id") %>'
                                        Visible='<%# !Convert.ToBoolean(Eval("is_active")) %>' />

                                    <br />

                                    <asp:Button ID="btnDelete" runat="server"
                                        Text="Delete"
                                        CssClass="btn btn-ios-danger btn-sm"
                                        CommandName="DeleteAnnouncement"
                                        CommandArgument='<%# Eval("announcement_id") %>'
                                        OnClientClick="return confirm('Delete this announcement?');" />
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

            </div>
        </div>
    </div>

</form>
</body>
</html>