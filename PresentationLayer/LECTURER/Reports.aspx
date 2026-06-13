<%@ Page Language="C#" AutoEventWireup="true"

    CodeBehind="Reports.aspx.cs"

    Inherits="Student_Information_Management_System.PresentationLayer.LECTURER.Reports" %>



<!DOCTYPE html>

<html>

<head runat="server">

    <title>Lecturer Reports</title>



    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />

    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />

    <link href="../../Content/DarkTheme.css" rel="stylesheet" />

    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />

    <script src="../../Content/Theme.js"></script>



    <style>

        .report-icon {

            width: 44px;

            height: 44px;

            border-radius: 16px;

            background: rgba(37,99,235,.12);

            color: #2563eb;

            display: flex;

            align-items: center;

            justify-content: center;

            font-size: 21px;

            margin-bottom: 14px;

        }



        .sidebar a i,

        .hero-card i,

        .table-header i,

        .form-header i {

            color: #2563eb;

        }



        .topbar-button-wrap {

            position: relative;

            display: inline-flex;

            align-items: center;

        }



        .topbar-button-wrap i {

            position: absolute;

            left: 12px;

            color: #2563eb;

            font-size: 15px;

            z-index: 2;

            pointer-events: none;

        }



        .topbar-icon-button {

            padding-left: 34px !important;

        }



        .report-section-title {

            font-weight: 800;

            margin-bottom: 10px;

        }



        .mini-help i {

            color: #2563eb;

        }



        @media print {

            .no-print,

            .topbar,

            .sidebar,

            .filter-card,

            .export-card {

                display: none !important;

            }



            body {

                background: #ffffff !important;

            }



            .glass-card,

            .table-card {

                box-shadow: none !important;

                border: 1px solid #cccccc !important;

            }

        }

    </style>



    <script>

        function printReport() {

            window.print();

        }

    </script>

</head>



<body>

<form id="form1" runat="server">



<nav class="navbar topbar px-4 py-3 no-print">

    <span class="navbar-brand fw-bold">

        <span class="blue-dot"></span>SIMS Lecturer Portal

    </span>



    <div class="d-flex gap-2">

        <span class="topbar-button-wrap">

            <i class="bi bi-grid-1x2-fill"></i>

            <a href="LecturerDashboard.aspx" class="btn btn-ios-light btn-sm topbar-icon-button">Dashboard</a>

        </span>



        <span class="topbar-button-wrap">

            <i class="bi bi-bell-fill"></i>

            <a href="Notifications.aspx" class="btn btn-ios-light btn-sm topbar-icon-button">Notifications</a>

        </span>



        <span class="topbar-button-wrap">

            <i class="bi bi-box-arrow-right"></i>

            <asp:Button ID="btnLogout" runat="server"

                Text="Logout"

                CssClass="btn btn-ios-light btn-sm topbar-icon-button"

                OnClick="btnLogout_Click" />

        </span>

    </div>

</nav>



<div class="container-fluid dashboard-shell">

<div class="row">



<div class="col-md-2 sidebar p-3 no-print">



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

    <a href="Notifications.aspx"><i class="bi bi-bell-fill me-2"></i>Notifications</a>

    <a href="Reports.aspx" class="active"><i class="bi bi-file-earmark-bar-graph-fill me-2"></i>Reports</a>



</div>



<div class="col-md-10 p-4">



    <div class="glass-card hero-card mb-4">

        <h2 class="fw-bold mb-1">

            <i class="bi bi-file-earmark-bar-graph-fill me-2"></i>

            Lecturer Reports

        </h2>

        <p class="text-muted mb-0">

            Generate attendance, grade, course performance and risk student reports.

        </p>

    </div>



    <asp:Label ID="lblMessage" runat="server" CssClass="d-block text-center fw-bold mb-3" />



    <div class="glass-card form-card mb-4 filter-card no-print">

        <div class="form-header">

            <h5 class="fw-bold mb-1">

                <i class="bi bi-filter-circle-fill me-2"></i>Report Filters

            </h5>

            <div class="mini-help">Choose course, academic year and semester before generating reports.</div>

        </div>



        <div class="form-body">

            <div class="row g-3 align-items-end">



                <div class="col-md-4">

                    <label class="form-label">Course</label>

                    <asp:DropDownList ID="ddlCourse" runat="server" CssClass="form-select" />

                </div>



                <div class="col-md-3">

                    <label class="form-label">Academic Year</label>

                    <asp:DropDownList ID="ddlAcademicYear" runat="server" CssClass="form-select" />

                </div>



                <div class="col-md-3">

                    <label class="form-label">Semester</label>

                    <asp:DropDownList ID="ddlSemester" runat="server" CssClass="form-select" />

                </div>



                <div class="col-md-2">

                    <asp:Button ID="btnGenerate" runat="server"

                        Text="Generate"

                        CssClass="btn btn-ios-primary w-100"

                        OnClick="btnGenerate_Click" />

                </div>



            </div>

        </div>

    </div>



    <div class="row g-4 mb-4">



        <div class="col-md-3">

            <div class="glass-card p-4">

                <div class="report-icon"><i class="bi bi-book-fill"></i></div>

                <div class="mini-help"><i class="bi bi-check2-circle"></i> Courses</div>

                <h2 class="fw-bold mb-0"><asp:Label ID="lblCourses" runat="server" Text="0" /></h2>

            </div>

        </div>



        <div class="col-md-3">

            <div class="glass-card p-4">

                <div class="report-icon"><i class="bi bi-people-fill"></i></div>

                <div class="mini-help"><i class="bi bi-person-lines-fill"></i> Students</div>

                <h2 class="fw-bold mb-0"><asp:Label ID="lblStudents" runat="server" Text="0" /></h2>

            </div>

        </div>



        <div class="col-md-3">

            <div class="glass-card p-4">

                <div class="report-icon"><i class="bi bi-calendar2-check-fill"></i></div>

                <div class="mini-help"><i class="bi bi-percent"></i> Avg Attendance</div>

                <h2 class="fw-bold mb-0"><asp:Label ID="lblAvgAttendance" runat="server" Text="0%" /></h2>

            </div>

        </div>



        <div class="col-md-3">

            <div class="glass-card p-4">

                <div class="report-icon"><i class="bi bi-exclamation-triangle-fill"></i></div>

                <div class="mini-help"><i class="bi bi-bell-fill"></i> Risk Students</div>

                <h2 class="fw-bold mb-0"><asp:Label ID="lblRiskStudents" runat="server" Text="0" /></h2>

            </div>

        </div>



    </div>



    <div class="glass-card p-4 mb-4 export-card no-print">

        <h5 class="fw-bold mb-3">

            <i class="bi bi-download me-2 text-primary"></i>Export Report

        </h5>



        <asp:Button ID="btnPrint" runat="server"

            Text="Print Report"

            CssClass="btn btn-ios-primary"

            OnClientClick="printReport(); return false;" />



        <asp:Button ID="btnExportCsv" runat="server"

            Text="Export CSV"

            CssClass="btn btn-ios-light ms-2"

            OnClick="btnExportCsv_Click" />

    </div>



    <div class="row g-4 mb-4">



        <div class="col-lg-6">

            <div class="glass-card table-card h-100">

                <div class="table-header">

                    <h5 class="fw-bold mb-1"><i class="bi bi-calendar-week-fill me-2"></i>Attendance Report</h5>

                    <div class="mini-help">Student attendance summary for selected course.</div>

                </div>

                <div class="p-3 table-responsive">

                    <asp:GridView ID="gvAttendanceReport" runat="server"

                        CssClass="table table-bordered table-hover"

                        AutoGenerateColumns="true"

                        GridLines="None">

                    </asp:GridView>

                </div>

            </div>

        </div>



        <div class="col-lg-6">

            <div class="glass-card table-card h-100">

                <div class="table-header">

                    <h5 class="fw-bold mb-1"><i class="bi bi-award-fill me-2"></i>Grade Report</h5>

                    <div class="mini-help">Course marks and grade distribution summary.</div>

                </div>

                <div class="p-3 table-responsive">

                    <asp:GridView ID="gvGradeReport" runat="server"

                        CssClass="table table-bordered table-hover"

                        AutoGenerateColumns="true"

                        GridLines="None">

                    </asp:GridView>

                </div>

            </div>

        </div>



    </div>



    <div class="row g-4">



        <div class="col-lg-6">

            <div class="glass-card table-card h-100">

                <div class="table-header">

                    <h5 class="fw-bold mb-1"><i class="bi bi-exclamation-octagon-fill me-2"></i>Risk Students Report</h5>

                    <div class="mini-help">Students with low attendance or weak academic performance.</div>

                </div>

                <div class="p-3 table-responsive">

                    <asp:GridView ID="gvRiskReport" runat="server"

                        CssClass="table table-bordered table-hover"

                        AutoGenerateColumns="true"

                        GridLines="None">

                    </asp:GridView>

                </div>

            </div>

        </div>



        <div class="col-lg-6">

            <div class="glass-card table-card h-100">

                <div class="table-header">

                    <h5 class="fw-bold mb-1"><i class="bi bi-graph-up-arrow me-2"></i>Course Performance Report</h5>

                    <div class="mini-help">Average score and enrolment performance by course.</div>

                </div>

                <div class="p-3 table-responsive">

                    <asp:GridView ID="gvCoursePerformance" runat="server"

                        CssClass="table table-bordered table-hover"

                        AutoGenerateColumns="true"

                        GridLines="None">

                    </asp:GridView>

                </div>

            </div>

        </div>



    </div>



</div>



</div>

</div>



</form>

</body>

</html>
