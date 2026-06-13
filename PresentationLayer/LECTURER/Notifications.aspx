<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="Notifications.aspx.cs"
    Inherits="Student_Information_Management_System.PresentationLayer.LECTURER.Notifications" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Lecturer Notification Management</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <script src="../../Content/Theme.js"></script>
</head>

<body>
<form id="form1" runat="server">

<asp:HiddenField ID="hfNotificationID" runat="server" />

<nav class="navbar topbar px-4 py-3">
    <span class="navbar-brand fw-bold">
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
    <a href="MyStudents.aspx"><i class="bi bi-people-fill me-2"></i>My Students</a>

    <div class="section-title">Academic</div>

    <a href="Attendance.aspx"><i class="bi bi-calendar2-check-fill me-2"></i>Attendance</a>
    <a href="GradeManagement.aspx"><i class="bi bi-pencil-square me-2"></i>Grade Management</a>
    <a href="CourseAnalytics.aspx"><i class="bi bi-graph-up-arrow me-2"></i>Course Analytics</a>
    <a href="RiskStudents.aspx"><i class="bi bi-exclamation-octagon-fill me-2"></i>Risk Students</a>

    <div class="section-title">Communication</div>

    <a href="Announcements.aspx"><i class="bi bi-megaphone-fill me-2"></i>Announcements</a>
    <a href="Messages.aspx"><i class="bi bi-envelope-fill me-2"></i>Messages</a>
    <a href="Notifications.aspx" class="active"><i class="bi bi-bell-fill me-2"></i>Notifications</a>
    <a href="Reports.aspx"><i class="bi bi-file-earmark-bar-graph-fill me-2"></i>Reports</a>

</div>

<div class="col-md-10 p-4">

    <div class="glass-card hero-card mb-4">
        <h2 class="fw-bold mb-1">
            <i class="bi bi-bell-fill me-2 text-primary"></i>
            Notification Centre
        </h2>
        <p class="text-muted mb-0">
            Create, view and manage internal SIMS notifications.
        </p>
    </div>

    <div class="glass-card form-card mb-4">

        <div class="form-header">
            <h5 class="fw-bold mb-1">Create Notification</h5>
            <div class="mini-help">
                Send reminders or alerts to specific users, all students, all lecturers or all users.
            </div>
        </div>

        <div class="form-body">
            <div class="row g-4">

                <div class="col-md-4">
                    <label class="form-label">Send Mode</label>
                    <asp:DropDownList ID="ddlSendMode" runat="server"
                        CssClass="form-select"
                        AutoPostBack="true"
                        OnSelectedIndexChanged="ddlSendMode_SelectedIndexChanged">
                        <asp:ListItem Text="Specific User" Value="Specific" />
                        <asp:ListItem Text="All Students" Value="Students" />
                        <asp:ListItem Text="All Lecturers" Value="Lecturers" />
                        <asp:ListItem Text="All Users" Value="All" />
                    </asp:DropDownList>
                </div>

                <div class="col-md-4">
                    <label class="form-label">Send To Specific User</label>
                    <asp:DropDownList ID="ddlUser" runat="server"
                        CssClass="form-select">
                    </asp:DropDownList>
                </div>

                <div class="col-md-4">
                    <label class="form-label">Notification Type</label>
                    <asp:DropDownList ID="ddlType" runat="server"
                        CssClass="form-select">
                        <asp:ListItem Text="General" Value="General" />
                        <asp:ListItem Text="Academic" Value="Academic" />
                        <asp:ListItem Text="Attendance" Value="Attendance" />
                        <asp:ListItem Text="Enrolment" Value="Enrolment" />
                        <asp:ListItem Text="Fee" Value="Fee" />
                        <asp:ListItem Text="System" Value="System" />
                    </asp:DropDownList>
                </div>

                <div class="col-12">
                    <label class="form-label">Message</label>
                    <asp:TextBox ID="txtMessage" runat="server"
                        CssClass="form-control"
                        TextMode="MultiLine"
                        Rows="5"
                        placeholder="Write notification message..." />
                </div>

                <div class="col-12 mt-3">

                    <asp:Button ID="btnSend" runat="server"
                        Text="Send Notification"
                        CssClass="btn btn-ios-primary"
                        OnClick="btnSend_Click" />

                    <asp:Button ID="btnMarkRead" runat="server"
                        Text="Mark as Read"
                        CssClass="btn btn-ios-warning ms-2"
                        OnClick="btnMarkRead_Click" />

                    <asp:Button ID="btnDelete" runat="server"
                        Text="Delete Notification"
                        CssClass="btn btn-ios-danger ms-2"
                        OnClick="btnDelete_Click"
                        OnClientClick="return confirm('Are you sure you want to delete this notification?');" />

                    <asp:Button ID="btnClear" runat="server"
                        Text="Clear"
                        CssClass="btn btn-ios-light ms-2"
                        OnClick="btnClear_Click" />

                </div>

                <div class="col-12">
                    <asp:Label ID="lblMessage" runat="server"
                        CssClass="fw-bold" />
                </div>

            </div>
        </div>

    </div>

    <div class="glass-card table-card">

        <div class="table-header">
            <h5 class="fw-bold mb-1">Notification List</h5>
            <div class="mini-help">
                Select a notification to mark as read or delete.
            </div>
        </div>

        <div class="p-3">

            <div class="row mb-3 g-3 align-items-end">

                <div class="col-md-5">
                    <label class="form-label">Search</label>
                    <asp:TextBox ID="txtSearch" runat="server"
                        CssClass="form-control"
                        placeholder="Search user, type or message" />
                </div>

                <div class="col-md-3">
                    <label class="form-label">Read Status</label>
                    <asp:DropDownList ID="ddlReadStatus" runat="server"
                        CssClass="form-select">
                        <asp:ListItem Text="All Notifications" Value="All" />
                        <asp:ListItem Text="Unread" Value="Unread" />
                        <asp:ListItem Text="Read" Value="Read" />
                    </asp:DropDownList>
                </div>

                <div class="col-md-4">
                    <asp:Button ID="btnSearch" runat="server"
                        Text="Search"
                        CssClass="btn btn-ios-primary"
                        OnClick="btnSearch_Click" />

                    <asp:Button ID="btnResetSearch" runat="server"
                        Text="Reset"
                        CssClass="btn btn-ios-light ms-2"
                        OnClick="btnResetSearch_Click" />
                </div>

            </div>

            <div class="table-responsive">

                <asp:GridView ID="gvNotifications" runat="server"
                    CssClass="table table-bordered table-hover"
                    AutoGenerateColumns="False"
                    DataKeyNames="notification_id"
                    GridLines="None"
                    OnSelectedIndexChanged="gvNotifications_SelectedIndexChanged">

                    <Columns>
                        <asp:CommandField ShowSelectButton="True" SelectText="View" />

                        <asp:BoundField DataField="notification_id" HeaderText="ID" />
                        <asp:BoundField DataField="username" HeaderText="User" />
                        <asp:BoundField DataField="role" HeaderText="Role" />
                        <asp:BoundField DataField="type" HeaderText="Type" />
                        <asp:BoundField DataField="read_status" HeaderText="Status" />
                        <asp:BoundField DataField="created_at" HeaderText="Created At" DataFormatString="{0:yyyy-MM-dd HH:mm}" />

                        <asp:TemplateField HeaderText="Message">
                            <ItemTemplate>
                                <div style="max-width:480px; white-space:normal;">
                                    <%# Eval("message") %>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>

                    <EmptyDataTemplate>
                        <div class="text-center text-muted p-3">
                            No notifications found.
                        </div>
                    </EmptyDataTemplate>

                </asp:GridView>

            </div>

        </div>

    </div>

</div>

</div>
</div>

</form>
</body>
</html>