<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="UserManagement.aspx.cs"
    Inherits="Student_Information_Management_System.HOP.UserManagement" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>User Management</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <script src="../../Content/Theme.js"></script>
</head>

<body>
<form id="form1" runat="server">

<asp:HiddenField ID="hfUserID" runat="server" />

<nav class="navbar topbar px-4 py-3">
    <span class="navbar-brand fw-bold">
        <span class="blue-dot"></span>SIMS College Portal
    </span>

    <a href="AdminDashboard.aspx" class="btn btn-ios-light btn-sm">Back to Dashboard</a>
</nav>

<div class="container-fluid page-shell mt-4 mb-5 px-4">

    <div class="glass-card hero-card mb-4">
        <h2 class="fw-bold mb-1">
            <i class="bi bi-people-fill me-2 text-primary"></i>User Management
        </h2>
        <p class="text-muted mb-0">View, search, activate and deactivate SIMS users.</p>
    </div>

    <asp:Label ID="lblMessage" runat="server" CssClass="d-block text-center fw-bold mb-3" />

    <div class="row g-4 mb-4">
        <div class="col-md-3">
            <div class="metric-card">
                <div class="metric-title">Total Users</div>
                <div class="metric-value"><asp:Label ID="lblTotalUsers" runat="server" Text="0" /></div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="metric-card">
                <div class="metric-title">Students</div>
                <div class="metric-value"><asp:Label ID="lblStudents" runat="server" Text="0" /></div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="metric-card">
                <div class="metric-title">Lecturers</div>
                <div class="metric-value"><asp:Label ID="lblLecturers" runat="server" Text="0" /></div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="metric-card">
                <div class="metric-title">Inactive Users</div>
                <div class="metric-value"><asp:Label ID="lblInactiveUsers" runat="server" Text="0" /></div>
            </div>
        </div>
    </div>

    <div class="glass-card form-card mb-4">
        <div class="form-header">
            <h5 class="fw-bold mb-1">Selected User Details</h5>
            <div class="mini-help">Select a user from the list below.</div>
        </div>

        <div class="form-body">
            <div class="row g-4">
                <div class="col-md-3">
                    <label class="form-label">User ID</label>
                    <asp:TextBox ID="txtUserID" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>

                <div class="col-md-3">
                    <label class="form-label">Username</label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>

                <div class="col-md-3">
                    <label class="form-label">Role</label>
                    <asp:TextBox ID="txtRole" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>

                <div class="col-md-3">
                    <label class="form-label">Status</label>
                    <asp:TextBox ID="txtStatus" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>

                <div class="col-md-6">
                    <label class="form-label">Email</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>

                <div class="col-md-6">
                    <label class="form-label">Created At</label>
                    <asp:TextBox ID="txtCreatedAt" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>

                <div class="col-12 mt-3">
                    <asp:Button ID="btnActivate" runat="server"
                        Text="Activate User"
                        CssClass="btn btn-ios-success"
                        OnClick="btnActivate_Click" />

                    <asp:Button ID="btnDeactivate" runat="server"
                        Text="Deactivate User"
                        CssClass="btn btn-ios-danger ms-2"
                        OnClick="btnDeactivate_Click"
                        OnClientClick="return confirm('Are you sure you want to deactivate this user?');" />

                    <asp:Button ID="btnClear" runat="server"
                        Text="Clear"
                        CssClass="btn btn-ios-light ms-2"
                        OnClick="btnClear_Click" />
                </div>
            </div>
        </div>
    </div>

    <div class="glass-card table-card">
        <div class="table-header">
            <h5 class="fw-bold mb-1">User List</h5>
            <div class="mini-help">Search and manage all SIMS user accounts.</div>
        </div>

        <div class="p-3">
            <div class="row mb-3 g-3 align-items-end">
                <div class="col-md-5">
                    <label class="form-label">Search</label>
                    <asp:TextBox ID="txtSearch" runat="server"
                        CssClass="form-control"
                        placeholder="Search username, email or role" />
                </div>

                <div class="col-md-3">
                    <label class="form-label">Role</label>
                    <asp:DropDownList ID="ddlRole" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Roles" Value="All" />
                        <asp:ListItem Text="Students" Value="STUDENT" />
                        <asp:ListItem Text="Lecturers" Value="LECTURER" />
                        <asp:ListItem Text="HOP" Value="HOP" />
                        <asp:ListItem Text="HOP Admin" Value="HOP_ADMIN" />
                    </asp:DropDownList>
                </div>

                <div class="col-md-2">
                    <label class="form-label">Status</label>
                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All" Value="All" />
                        <asp:ListItem Text="Active" Value="Active" />
                        <asp:ListItem Text="Inactive" Value="Inactive" />
                    </asp:DropDownList>
                </div>

                <div class="col-md-2">
                    <asp:Button ID="btnSearch" runat="server"
                        Text="Search"
                        CssClass="btn btn-ios-primary w-100"
                        OnClick="btnSearch_Click" />
                </div>
            </div>

            <asp:Button ID="btnReset" runat="server"
                Text="Reset Search"
                CssClass="btn btn-ios-light mb-3"
                OnClick="btnReset_Click" />

            <div class="table-responsive">
                <asp:GridView ID="gvUsers" runat="server"
                    CssClass="table table-bordered table-hover"
                    AutoGenerateColumns="False"
                    DataKeyNames="user_id"
                    GridLines="None"
                    OnSelectedIndexChanged="gvUsers_SelectedIndexChanged">

                    <Columns>
                        <asp:CommandField ShowSelectButton="True" SelectText="View" />

                        <asp:BoundField DataField="user_id" HeaderText="ID" />
                        <asp:BoundField DataField="username" HeaderText="Username" />
                        <asp:BoundField DataField="email" HeaderText="Email" />
                        <asp:BoundField DataField="role" HeaderText="Role" />
                        <asp:BoundField DataField="status_text" HeaderText="Status" />
                        <asp:BoundField DataField="created_at" HeaderText="Created At" DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                    </Columns>

                    <EmptyDataTemplate>
                        <div class="text-center text-muted p-3">No users found.</div>
                    </EmptyDataTemplate>

                </asp:GridView>
            </div>
        </div>
    </div>

</div>

</form>
</body>
</html>