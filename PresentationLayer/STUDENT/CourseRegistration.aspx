<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="CourseRegistration.aspx.cs"
    Inherits="Student_Information_Management_System.Student.CourseRegistration" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Course Registration</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>

</head>

<body>
<form id="form1" runat="server">

    <nav class="navbar topbar px-4 py-3">
        <span class="navbar-brand fw-bold text-dark">
            <span class="blue-dot"></span>SIMS Student Portal
        </span>

        <div class="d-flex gap-2">
            <asp:Button ID="btnDashboard" runat="server"
                Text="Dashboard"
                CssClass="btn btn-ios-light btn-sm"
                OnClick="btnDashboard_Click" />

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
                    <i class="bi bi-grid-1x2-fill me-2"></i>
                    Dashboard
                </a>

                <a href="MyProfile.aspx">
                    <i class="bi bi-person-circle me-2"></i>
                    My Profile
                </a>

                <a href="CourseRegistration.aspx" class="active">
                    <i class="bi bi-journal-plus me-2"></i>
                    Course Registration
                </a>

                <div class="section-title">Academic</div>

                <a href="MyAttendance.aspx">
                    <i class="bi bi-calendar2-check-fill me-2"></i>
                    My Attendance
                </a>

                <a href="MyResults.aspx">
                    <i class="bi bi-award-fill me-2"></i>
                    My Results
                </a>

                <a href="AcademicTranscript.aspx">
                    <i class="bi bi-file-earmark-text-fill me-2"></i>
                    Transcript
                </a>

                <a href="PerformanceReport.aspx">
                    <i class="bi bi-graph-up-arrow me-2"></i>
                    Performance
                </a>

                <div class="section-title">Services</div>

                <a href="FeeStatement.aspx">
                    <i class="bi bi-credit-card-fill me-2"></i>
                    Fee Statement
                </a>

                <a href="Notifications.aspx">
                    <i class="bi bi-bell-fill me-2"></i>
                    Notifications
                </a>

                <a href="Messages.aspx">
                    <i class="bi bi-envelope-fill me-2"></i>
                    Messages
                </a>

                <a href="Announcements.aspx">
                    <i class="bi bi-megaphone-fill me-2"></i>
                    Announcements
                </a>
                
                <a href="AIAssistant.aspx">
                    <i class="bi bi-robot me-2"></i>AI Assistant
                </a>


            </div>

            <div class="col-md-10 p-4">

                <div class="hero-card mb-4">
                    <span class="pill">
                        <i class="bi bi-journal-plus me-1"></i>
                        Student Course Registration
                    </span>

                    <h2 class="fw-bold mt-3 mb-1">
                        Course Registration
                    </h2>

                    <p class="text-muted mb-0">
                        Register available courses and manage your pending enrolments.
                    </p>
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="d-block text-center fw-bold mb-3" />

                <div class="row g-4 mb-4">

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-book-fill"></i>
                            </div>

                            <div class="metric-title">Registered Courses</div>

                            <div class="metric-value">
                                <asp:Label ID="lblRegisteredCourses" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">
                                Approved and pending enrolments.
                            </div>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-hourglass-split"></i>
                            </div>

                            <div class="metric-title">Pending Requests</div>

                            <div class="metric-value">
                                <asp:Label ID="lblPendingCourses" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">
                                Waiting for HOP approval.
                            </div>
                        </div>
                    </div>

                    <div class="col-md-4">
                        <div class="metric-card">
                            <div class="metric-icon">
                                <i class="bi bi-lightning-charge-fill"></i>
                            </div>

                            <div class="metric-title">Total Credit Hours</div>

                            <div class="metric-value">
                                <asp:Label ID="lblCreditHours" runat="server" Text="0" />
                            </div>

                            <div class="metric-note">
                                Maximum allowed: 18 credit hours.
                            </div>
                        </div>
                    </div>

                </div>

                <div class="glass-panel p-4 mb-4">

                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-3">
                        <div>
                            <h5 class="fw-bold mb-1">
                                <i class="bi bi-search me-2 text-primary"></i>
                                Filter Courses
                            </h5>

                            <p class="mini-help mb-0">
                                Select semester or search by course code/name.
                            </p>
                        </div>

                        <asp:Button ID="btnRefresh" runat="server"
                            Text="Refresh"
                            CssClass="btn btn-ios-light"
                            OnClick="btnRefresh_Click" />
                    </div>

                    <div class="row g-3">

                        <div class="col-md-4">
                            <label class="form-label">Semester</label>
                            <asp:DropDownList ID="ddlSemester" runat="server"
                                CssClass="form-select"
                                AutoPostBack="true"
                                OnSelectedIndexChanged="ddlSemester_SelectedIndexChanged">
                                <asp:ListItem Text="All Semesters" Value="" />
                                <asp:ListItem Text="Semester 1" Value="Semester 1" />
                                <asp:ListItem Text="Semester 2" Value="Semester 2" />
                                <asp:ListItem Text="Semester 3" Value="Semester 3" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label">Search Course</label>
                            <asp:TextBox ID="txtSearch" runat="server"
                                CssClass="form-control"
                                placeholder="Search course code or course name" />
                        </div>

                        <div class="col-md-2 d-flex align-items-end">
                            <asp:Button ID="btnSearch" runat="server"
                                Text="Search"
                                CssClass="btn btn-ios-primary w-100"
                                OnClick="btnSearch_Click" />
                        </div>

                    </div>

                </div>

                <div class="glass-panel p-4 mb-4">

                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-journal-bookmark-fill me-2 text-primary"></i>
                        Available Courses
                    </h5>

                    <p class="mini-help">
                        Courses shown are active and belong to your programme.
                    </p>

                    <div class="table-responsive">
                        <asp:GridView ID="gvAvailableCourses" runat="server"
                            CssClass="table table-bordered table-hover"
                            AutoGenerateColumns="False"
                            GridLines="None"
                            DataKeyNames="course_id"
                            OnRowCommand="gvAvailableCourses_RowCommand">

                            <Columns>
                                <asp:BoundField DataField="course_code" HeaderText="Code" />
                                <asp:BoundField DataField="course_name" HeaderText="Course Name" />
                                <asp:BoundField DataField="credit_hours" HeaderText="Credit Hours" />
                                <asp:BoundField DataField="semester" HeaderText="Semester" />
                                <asp:BoundField DataField="available_seats" HeaderText="Seats Left" />

                                <asp:TemplateField HeaderText="Action">
                                    <ItemTemplate>
                                        <asp:Button ID="btnRegister" runat="server"
                                            Text="Register"
                                            CssClass="btn btn-ios-primary btn-sm"
                                            CommandName="RegisterCourse"
                                            CommandArgument='<%# Container.DataItemIndex %>'
                                            OnClientClick="return confirm('Are you sure you want to register this course?');" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>

                            <EmptyDataTemplate>
                                <div class="text-center text-muted p-3">
                                    No available courses found.
                                </div>
                            </EmptyDataTemplate>

                        </asp:GridView>
                    </div>

                </div>

                <div class="glass-panel p-4">

                    <h5 class="fw-bold mb-2">
                        <i class="bi bi-check2-square me-2 text-primary"></i>
                        My Registered Courses
                    </h5>

                    <p class="mini-help">
                        Only pending enrolments can be dropped. Approved courses must be reviewed by HOP.
                    </p>

                    <div class="table-responsive">
                        <asp:GridView ID="gvRegisteredCourses" runat="server"
                            CssClass="table table-bordered table-hover"
                            AutoGenerateColumns="False"
                            GridLines="None"
                            DataKeyNames="enrolment_id,status"
                            OnRowCommand="gvRegisteredCourses_RowCommand"
                            OnRowDataBound="gvRegisteredCourses_RowDataBound">

                            <Columns>
                                <asp:BoundField DataField="course_code" HeaderText="Code" />
                                <asp:BoundField DataField="course_name" HeaderText="Course Name" />
                                <asp:BoundField DataField="credit_hours" HeaderText="Credit Hours" />
                                <asp:BoundField DataField="semester" HeaderText="Semester" />
                                <asp:BoundField DataField="academic_year" HeaderText="Academic Year" />
                                <asp:BoundField DataField="status" HeaderText="Status" />

                                <asp:TemplateField HeaderText="Action">
                                    <ItemTemplate>
                                        <asp:Button ID="btnDrop" runat="server"
                                            Text="Drop"
                                            CssClass="btn btn-ios-danger btn-sm"
                                            CommandName="DropCourse"
                                            CommandArgument='<%# Container.DataItemIndex %>'
                                            OnClientClick="return confirm('Are you sure you want to drop this course?');" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>

                            <EmptyDataTemplate>
                                <div class="text-center text-muted p-3">
                                    You have not registered any courses yet.
                                </div>
                            </EmptyDataTemplate>

                        </asp:GridView>
                    </div>

                </div>

            </div>

        </div>
    </div>

</form>
</body>
</html>