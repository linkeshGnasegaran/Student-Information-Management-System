<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="MyProfile.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.MyProfile" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>My Profile</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />

    <style>
        .password-wrapper {
            position: relative;
        }

        .password-wrapper .form-control {
            padding-right: 48px;
        }

        .password-toggle {
            position: absolute;
            right: 18px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #64748b;
            font-size: 18px;
            transition: all .25s ease;
            z-index: 5;
        }

        .password-toggle:hover {
            color: #2563eb;
            transform: translateY(-50%) scale(1.15);
            text-shadow:
                0 0 10px rgba(37,99,235,.45),
                0 0 20px rgba(34,211,238,.30);
        }
    </style>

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

        function togglePassword(id, icon) {
            var textbox = document.getElementById(id);

            if (textbox.type === "password") {
                textbox.type = "text";
                icon.classList.remove("bi-eye-fill");
                icon.classList.add("bi-eye-slash-fill");
            }
            else {
                textbox.type = "password";
                icon.classList.remove("bi-eye-slash-fill");
                icon.classList.add("bi-eye-fill");
            }
        }
    </script>
</head>

<body>
<form id="form1" runat="server">

<nav class="navbar topbar px-4 py-3">
    <span class="navbar-brand fw-bold">
        <span class="blue-dot"></span>SIMS Student Portal
    </span>

    <div class="d-flex gap-2">
        <asp:Button ID="btnBackDashboard" runat="server"
            Text="Dashboard"
            CssClass="btn btn-ios-light btn-sm"
            OnClick="btnBackDashboard_Click" />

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

    <a href="MyProfile.aspx" class="active">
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
            <i class="bi bi-person-vcard-fill me-1"></i>
            Student Profile
        </span>

        <h2 class="fw-bold mt-3 mb-1">
            My Academic Profile
        </h2>

        <p class="text-muted mb-0">
            View your academic identity, update contact details, manage appearance, and change your password securely.
        </p>
    </div>

    <asp:Label ID="lblMessage" runat="server"
        CssClass="d-block text-center fw-bold mb-3" />

    <div class="row g-4">

        <div class="col-lg-8">
            <div class="glass-panel p-4 h-100">

                <h5 class="fw-bold mb-3">
                    <i class="bi bi-person-lines-fill me-2 text-primary"></i>
                    Personal & Academic Information
                </h5>

                <div class="row">

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Full Name</label>
                        <asp:TextBox ID="txtFullName" runat="server"
                            CssClass="form-control" ReadOnly="true" />
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Matric Number</label>
                        <asp:TextBox ID="txtMatric" runat="server"
                            CssClass="form-control readonly-matric" ReadOnly="true" />
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">NRIC / Passport</label>
                        <asp:TextBox ID="txtNRIC" runat="server"
                            CssClass="form-control" ReadOnly="true" />
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Date of Birth</label>
                        <asp:TextBox ID="txtDOB" runat="server"
                            CssClass="form-control" ReadOnly="true" />
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Programme</label>
                        <asp:TextBox ID="txtProgramme" runat="server"
                            CssClass="form-control" ReadOnly="true" />
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Academic Status</label>
                        <asp:TextBox ID="txtStatus" runat="server"
                            CssClass="form-control" ReadOnly="true" />
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Admission Year</label>
                        <asp:TextBox ID="txtAdmissionYear" runat="server"
                            CssClass="form-control" ReadOnly="true" />
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Current CGPA</label>
                        <asp:TextBox ID="txtCGPA" runat="server"
                            CssClass="form-control" ReadOnly="true" />
                    </div>

                </div>

            </div>
        </div>

        <div class="col-lg-4">

            <div class="metric-card mb-4">
                <div class="metric-icon">
                    <i class="bi bi-shield-check"></i>
                </div>

                <div class="metric-title">Email Verification</div>

                <div class="metric-value" style="font-size:22px;">
                    <asp:Label ID="lblEmailVerified" runat="server" Text="Not Verified" />
                </div>

                <div class="metric-note">
                    Your login security status.
                </div>
            </div>

            <div class="metric-card mb-4">
                <div class="metric-icon">
                    <i class="bi bi-mortarboard-fill"></i>
                </div>

                <div class="metric-title">Student Standing</div>

                <div class="metric-value" style="font-size:22px;">
                    <asp:Label ID="lblStanding" runat="server" Text="Good" />
                </div>

                <div class="metric-note">
                    Based on CGPA and account status.
                </div>
            </div>

            <div class="glass-panel p-4">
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

        </div>

    </div>

    <div class="row g-4 mt-1">

        <div class="col-lg-6">
            <div class="glass-panel p-4 h-100">

                <h5 class="fw-bold mb-3">
                    <i class="bi bi-envelope-at-fill me-2 text-primary"></i>
                    Contact Information
                </h5>

                <div class="mb-3">
                    <label class="form-label">Email Address</label>
                    <asp:TextBox ID="txtEmail" runat="server"
                        CssClass="form-control"
                        TextMode="Email"
                        placeholder="Enter email address" />
                </div>

                <div class="mb-3">
                    <label class="form-label">Phone Number</label>
                    <asp:TextBox ID="txtPhone" runat="server"
                        CssClass="form-control"
                        placeholder="Example: 0123456789" />
                </div>

                <asp:Button ID="btnUpdateContact" runat="server"
                    Text="Update Contact"
                    CssClass="btn btn-ios-primary"
                    OnClick="btnUpdateContact_Click"
                    OnClientClick="return confirm('Are you sure you want to update your contact details?');" />

            </div>
        </div>

        <div class="col-lg-6">
            <div class="glass-panel p-4 h-100">

                <h5 class="fw-bold mb-3">
                    <i class="bi bi-lock-fill me-2 text-primary"></i>
                    Change Password
                </h5>

                <div class="mb-3">
                    <label class="form-label">Current Password</label>

                    <div class="password-wrapper">
                        <asp:TextBox ID="txtCurrentPassword" runat="server"
                            CssClass="form-control"
                            TextMode="Password"
                            placeholder="Enter current password" />

                        <i class="bi bi-eye-fill password-toggle"
                           onclick="togglePassword('<%= txtCurrentPassword.ClientID %>', this)">
                        </i>
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label">New Password</label>

                    <div class="password-wrapper">
                        <asp:TextBox ID="txtNewPassword" runat="server"
                            CssClass="form-control"
                            TextMode="Password"
                            placeholder="Minimum 8 characters" />

                        <i class="bi bi-eye-fill password-toggle"
                           onclick="togglePassword('<%= txtNewPassword.ClientID %>', this)">
                        </i>
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label">Confirm Password</label>

                    <div class="password-wrapper">
                        <asp:TextBox ID="txtConfirmPassword" runat="server"
                            CssClass="form-control"
                            TextMode="Password"
                            placeholder="Confirm new password" />

                        <i class="bi bi-eye-fill password-toggle"
                           onclick="togglePassword('<%= txtConfirmPassword.ClientID %>', this)">
                        </i>
                    </div>
                </div>

                <asp:Button ID="btnChangePassword" runat="server"
                    Text="Change Password"
                    CssClass="btn btn-ios-light"
                    OnClick="btnChangePassword_Click"
                    OnClientClick="return confirm('Are you sure you want to change your password?');" />

            </div>
        </div>

    </div>

</div>

</div>
</div>

</form>
</body>
</html>