<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="MyProfile.aspx.cs"
    Inherits="Student_Information_Management_System.HOP.MyProfile" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>HOP My Profile</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />

    <script src="../../Content/Theme.js"></script>
</head>

<body>
<form id="form1" runat="server">

<nav class="navbar topbar px-4 py-3">
    <span class="navbar-brand fw-bold">
        <span class="blue-dot"></span>SIMS College Portal
    </span>

    <div class="d-flex gap-2">
        <a href="AdminDashboard.aspx" class="btn btn-ios-light btn-sm">Dashboard</a>

        <asp:Button ID="btnLogout" runat="server"
            Text="Logout"
            CssClass="btn btn-ios-light btn-sm"
            OnClick="btnLogout_Click" />
    </div>
</nav>

<div class="container-fluid page-shell mt-4 mb-5 px-4">

    <div class="glass-card hero-card mb-4">
        <h2 class="fw-bold mb-1">
            <i class="bi bi-person-circle me-2 text-primary"></i>
            HOP My Profile
        </h2>
        <p class="text-muted mb-0">
            Manage Head of Programme profile, email verification and appearance settings.
        </p>
    </div>

    <asp:Label ID="lblMessage" runat="server"
        CssClass="d-block text-center fw-bold mb-3" />

    <div class="row g-4">

        <div class="col-md-6">
            <div class="glass-card p-4 h-100">

                <h5 class="fw-bold mb-3">
                    <i class="bi bi-person-vcard-fill me-2 text-primary"></i>
                    Profile Information
                </h5>

                <label class="form-label">User ID</label>
                <asp:TextBox ID="txtUserID" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

                <label class="form-label">Username</label>
                <asp:TextBox ID="txtUsername" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

                <label class="form-label">Role</label>
                <asp:TextBox ID="txtRole" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

                <label class="form-label">Current Email</label>
                <asp:TextBox ID="txtCurrentEmail" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

                <label class="form-label">Account Status</label>
                <asp:TextBox ID="txtStatus" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

                <label class="form-label">Created At</label>
                <asp:TextBox ID="txtCreatedAt" runat="server"
                    CssClass="form-control mb-3"
                    ReadOnly="true" />

            </div>
        </div>

        <div class="col-md-6">

            <div class="glass-card p-4 mb-4">

                <h5 class="fw-bold mb-3">
                    <i class="bi bi-palette-fill me-2 text-primary"></i>
                    Appearance Preference
                </h5>

                <asp:DropDownList ID="ddlTheme"
                    runat="server"
                    CssClass="form-select mb-3"
                    data-theme-dropdown="true"
                    onchange="localStorage.setItem('SIMSTheme', this.value); applyTheme(this.value);">

                    <asp:ListItem Text="Light Mode" Value="Light" />
                    <asp:ListItem Text="Dark Mode" Value="Dark" />
                    <asp:ListItem Text="System Default" Value="System" />

                </asp:DropDownList>

                <p class="text-muted small mt-3 mb-0">
                    Theme changes instantly and is automatically remembered on this browser.
                </p>

            </div>

            <div class="glass-card p-4">

                <h5 class="fw-bold mb-3">
                    <i class="bi bi-envelope-check-fill me-2 text-primary"></i>
                    Change Email With Verification
                </h5>

                <label class="form-label">New Email</label>
                <asp:TextBox ID="txtNewEmail" runat="server"
                    CssClass="form-control mb-3"
                    TextMode="Email"
                    placeholder="Enter new email address" />

                <asp:Button ID="btnSendCode" runat="server"
                    Text="Send Verification Code"
                    CssClass="btn btn-ios-warning mb-3"
                    OnClick="btnSendCode_Click" />

                <hr />

                <label class="form-label">Verification Code</label>
                <asp:TextBox ID="txtVerificationCode" runat="server"
                    CssClass="form-control mb-3"
                    placeholder="Enter verification code" />

                <asp:Button ID="btnVerifyEmail" runat="server"
                    Text="Verify & Update Email"
                    CssClass="btn btn-ios-primary"
                    OnClick="btnVerifyEmail_Click" />

                <p class="text-muted small mt-3 mb-0">
                    Password change is not included because HOP login is managed at administrator level.
                </p>

            </div>

        </div>

    </div>

</div>

</form>
</body>
</html>