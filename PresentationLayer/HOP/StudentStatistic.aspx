<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="StudentStatistic.aspx.cs"
    Inherits="Student_Information_Management_System.HOP.StudentStatistic" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Student Statistics</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>

<body>
<form id="form1" runat="server">

<nav class="navbar topbar px-4 py-3">
    <span class="navbar-brand fw-bold">
        <span class="blue-dot"></span>SIMS College Portal
    </span>

    <a href="AdminDashboard.aspx" class="btn btn-ios-light btn-sm">
        Back to Dashboard
    </a>
</nav>

<div class="container-fluid page-shell mt-4 mb-5 px-4">

    <div class="glass-card hero-card mb-4">
        <h2 class="fw-bold mb-1">Student Statistics</h2>
        <p class="text-muted mb-0">
            Student performance, enrolment and academic risk analytics.
        </p>
    </div>

    <div class="row g-4 mb-4">

        <div class="col-md-3">
            <div class="metric-card">
                <div class="metric-title">Total Students</div>
                <div class="metric-value">
                    <asp:Label ID="lblTotalStudents" runat="server" Text="0" />
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="metric-card">
                <div class="metric-title">Active Students</div>
                <div class="metric-value">
                    <asp:Label ID="lblActiveStudents" runat="server" Text="0" />
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="metric-card">
                <div class="metric-title">Average CGPA</div>
                <div class="metric-value">
                    <asp:Label ID="lblAverageCGPA" runat="server" Text="0.00" />
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="metric-card">
                <div class="metric-title">Risk Students</div>
                <div class="metric-value">
                    <asp:Label ID="lblRiskStudents" runat="server" Text="0" />
                </div>
            </div>
        </div>

    </div>

    <div class="row g-4 mb-4">

        <div class="col-md-6">
            <div class="glass-card p-4 h-100">
                <h5 class="fw-bold mb-3">Student Status Distribution</h5>
                <canvas id="statusChart"></canvas>
            </div>
        </div>

        <div class="col-md-6">
            <div class="glass-card p-4 h-100">
                <h5 class="fw-bold mb-3">CGPA Distribution</h5>
                <canvas id="cgpaChart"></canvas>
            </div>
        </div>

    </div>

    <div class="glass-card table-card mb-4">
        <div class="table-header">
            <h5 class="fw-bold mb-1">Top Performing Students</h5>
            <div class="mini-help">Top 10 students based on CGPA.</div>
        </div>

        <div class="p-3 table-responsive">
            <asp:GridView ID="gvTopStudents" runat="server"
                CssClass="table table-bordered table-hover"
                AutoGenerateColumns="False"
                GridLines="None">

                <Columns>
                    <asp:BoundField DataField="student_id" HeaderText="Student ID" />
                    <asp:BoundField DataField="full_name" HeaderText="Student Name" />
                    <asp:BoundField DataField="matric_number" HeaderText="Matric No" />
                    <asp:BoundField DataField="cgpa" HeaderText="CGPA" />
                    <asp:BoundField DataField="status" HeaderText="Status" />
                </Columns>

            </asp:GridView>
        </div>
    </div>

    <div class="glass-card table-card">
        <div class="table-header">
            <h5 class="fw-bold mb-1">Risk Students</h5>
            <div class="mini-help">Students with CGPA below 2.00.</div>
        </div>

        <div class="p-3 table-responsive">
            <asp:GridView ID="gvRiskStudents" runat="server"
                CssClass="table table-bordered table-hover"
                AutoGenerateColumns="False"
                GridLines="None">

                <Columns>
                    <asp:BoundField DataField="student_id" HeaderText="Student ID" />
                    <asp:BoundField DataField="full_name" HeaderText="Student Name" />
                    <asp:BoundField DataField="matric_number" HeaderText="Matric No" />
                    <asp:BoundField DataField="cgpa" HeaderText="CGPA" />
                    <asp:BoundField DataField="status" HeaderText="Status" />
                </Columns>

            </asp:GridView>
        </div>
    </div>

</div>

<asp:Literal ID="litChartScript" runat="server" />

</form>
</body>
</html>