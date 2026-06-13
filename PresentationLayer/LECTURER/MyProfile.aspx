<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="MyProfile.aspx.cs"
    Inherits="Student_Information_Management_System.LECTURER.MyProfile" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>My Profile</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />

    <script>
        function applyTheme(theme) {
            if (theme === "System") {
                localStorage.setItem("SIMSTheme", "System");

                if (window.matchMedia &&
                    window.matchMedia("(prefers-color-scheme: dark)").matches) {
                    document.body.setAttribute("data-theme", "dark");
                } else {
                    document.body.setAttribute("data-theme", "light");
                }
            }
            else {
                localStorage.setItem("SIMSTheme", theme);
                document.body.setAttribute("data-theme", theme.toLowerCase());
            }
        }

        function loadTheme() {
            var savedTheme = localStorage.getItem("SIMSTheme") || "Light";

            if (savedTheme === "System") {
                if (window.matchMedia &&
                    window.matchMedia("(prefers-color-scheme: dark)").matches) {
                    document.body.setAttribute("data-theme", "dark");
                } else {
                    document.body.setAttribute("data-theme", "light");
                }
            }
            else {
                document.body.setAttribute("data-theme", savedTheme.toLowerCase());
            }

            var ddl = document.getElementById("ddlTheme");
            if (ddl) {
                ddl.value = savedTheme;
            }
        }

        window.onload = loadTheme;
    </script>
</head>

<body>
<form id="form1" runat="server">

<nav class="navbar topbar px-4 py-3">
    <span class="navbar-brand fw-bold text-dark">
        <span class="blue-dot"></span>SIMS Lecturer Portal
    </span>

    <asp:Button ID="btnLogout" runat="server"
        Text="Logout"
        CssClass="btn btn-ios-light btn-sm"
        OnClick="btnLogout_Click" />
</nav>

<div class="container-fluid">
<div class="row">

<div class="col-md-2 sidebar p-3">

    <div class="section-title">Lecturer</div>

    <a href="LecturerDashboard.aspx">
        <i class="bi bi-grid-1x2-fill me-2"></i>Dashboard
    </a>

    <a href="MyProfile.aspx" class="active">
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

    <div class="section-title">Reports</div>

    <a href="Reports.aspx">
        <i class="bi bi-file-earmark-bar-graph-fill me-2"></i>Reports
    </a>

</div>

<div class="col-md-10 p-4">

    <div class="glass-card hero-card mb-4">
        <h2 class="fw-bold mb-1">
            <i class="bi bi-person-circle me-2 text-primary"></i>
            My Profile
        </h2>
        <p class="text-muted mb-0">
            Manage lecturer profile, appearance preference and secure password verification.
        </p>
    </div>

    <asp:Label ID="lblMessage" runat="server"
        CssClass="d-block text-center fw-bold mb-3" />

    <div class="row g-4">

        <div class="col-md-6">
            <div class="glass-card p-4 h-100">

                <h5 class="fw-bold mb-3">Lecturer Information</h5>

                <label class="form-label">Staff ID</label>
                <asp:TextBox ID="txtStaffID" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

                <label class="form-label">Full Name</label>
                <asp:TextBox ID="txtFullName" runat="server"
                    CssClass="form-control mb-3"
                    MaxLength="100" />

                <label class="form-label">NRIC / Passport</label>
                <asp:TextBox ID="txtNRIC" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

                <label class="form-label">Email</label>
                <asp:TextBox ID="txtEmail" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

                <label class="form-label">Specialisation</label>
                <asp:TextBox ID="txtSpecialisation" runat="server"
                    CssClass="form-control mb-3"
                    MaxLength="100" />

                <label class="form-label">Hire Date</label>
                <asp:TextBox ID="txtHireDate" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

                <label class="form-label">Status</label>
                <asp:TextBox ID="txtStatus" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

                <asp:Button ID="btnUpdateProfile" runat="server"
                    Text="Update Profile"
                    CssClass="btn btn-ios-primary"
                    OnClick="btnUpdateProfile_Click" />

            </div>
        </div>

        <div class="col-md-6">

            <div class="glass-card p-4 mb-4">
                <h5 class="fw-bold mb-3">
                    <i class="bi bi-palette-fill me-2 text-primary"></i>
                    Appearance Preference
                </h5>

                <asp:DropDownList ID="ddlTheme" runat="server"
                    CssClass="form-select mb-3"
                    onchange="applyTheme(this.value)">
                    <asp:ListItem Text="Light Mode" Value="Light" />
                    <asp:ListItem Text="Dark Mode" Value="Dark" />
                    <asp:ListItem Text="System Default" Value="System" />
                </asp:DropDownList>

                <p class="text-muted small mb-0">
                    Theme changes instantly and is saved in this browser.
                </p>
            </div>

            <div class="glass-card p-4">
                <h5 class="fw-bold mb-3">
                    <i class="bi bi-shield-lock-fill me-2 text-primary"></i>
                    Secure Password Change
                </h5>

                <label class="form-label">Current Password</label>
                <asp:TextBox ID="txtCurrentPassword" runat="server"
                    CssClass="form-control mb-3"
                    TextMode="Password" />

                <label class="form-label">New Password</label>
                <asp:TextBox ID="txtNewPassword" runat="server"
                    CssClass="form-control mb-3"
                    TextMode="Password" />

                <label class="form-label">Confirm New Password</label>
                <asp:TextBox ID="txtConfirmPassword" runat="server"
                    CssClass="form-control mb-3"
                    TextMode="Password" />

                <asp:Button ID="btnRequestPasswordChange" runat="server"
                    Text="Send Verification Code"
                    CssClass="btn btn-ios-warning mb-3"
                    OnClick="btnRequestPasswordChange_Click" />

                <hr />

                <label class="form-label">Email Verification Code</label>
                <asp:TextBox ID="txtVerificationCode" runat="server"
                    CssClass="form-control mb-3"
                    placeholder="Enter code sent to email" />

                <asp:Button ID="btnVerifyPasswordChange" runat="server"
                    Text="Verify & Change Password"
                    CssClass="btn btn-ios-primary"
                    OnClick="btnVerifyPasswordChange_Click" />

                <p class="text-muted small mt-3 mb-0">
                    Password will only be changed after email verification.
                </p>
            </div>

        </div>

    </div>

</div>

</div>
</div>

</form>
</body>
</html>