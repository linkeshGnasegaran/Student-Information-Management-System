<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="ManageCourses.aspx.cs"
    Inherits="Student_Information_Management_System.HOP.ManageCourses" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Manage Courses</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>
</head>

<body>
<form id="form1" runat="server">

    <asp:HiddenField ID="hfCourseID" runat="server" />

    <nav class="navbar topbar px-4 py-3">
        <span class="navbar-brand fw-bold text-dark">
            <span class="blue-dot"></span>SIMS College Portal
        </span>

        <a href="AdminDashboard.aspx" class="btn btn-ios-light btn-sm">
            Back to Dashboard
        </a>
    </nav>

    <div class="container-fluid page-shell mt-4 mb-5 px-4">

        <div class="glass-card hero-card mb-4">
            <h2 class="fw-bold mb-1">Manage Courses</h2>
            <p class="text-muted mb-0">
                Create and manage programme courses. Every new course is automatically configured with the RM 1,900.00 subject fee for the selected academic period.
            </p>
        </div>

        <div class="glass-card form-card mb-4">

            <div class="form-header">
                <h5 class="fw-bold mb-1">Course and Fee Setup</h5>
                <div class="mini-help">
                    Course codes are unique across the whole university. A duplicate code cannot be saved, even if spaces or lowercase letters are used.
                </div>
            </div>

            <div class="form-body">

                <div class="row g-4">

                    <div class="col-md-4">
                        <label class="form-label">Programme</label>
                        <asp:DropDownList ID="ddlProgramme" runat="server"
                            CssClass="form-select">
                        </asp:DropDownList>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Course Name</label>
                        <asp:TextBox ID="txtCourseName" runat="server"
                            CssClass="form-control"
                            MaxLength="100"
                            placeholder="Example: Database Systems" />
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Course Code</label>
                        <asp:TextBox ID="txtCourseCode" runat="server"
                            CssClass="form-control"
                            MaxLength="20"
                            placeholder="Example: CSC102" />
                        <div class="mini-help mt-1">
                            Letters, numbers and hyphen only. Example: CSC102 or CSC-102.
                        </div>
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Credit Hours</label>
                        <asp:TextBox ID="txtCreditHours" runat="server"
                            CssClass="form-control"
                            TextMode="Number"
                            min="1"
                            max="6"
                            placeholder="Example: 4" />
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Course Semester</label>
                        <asp:DropDownList ID="ddlSemester" runat="server"
                            CssClass="form-select">
                            <asp:ListItem Text="Semester 1" Value="Semester 1" />
                            <asp:ListItem Text="Semester 2" Value="Semester 2" />
                            <asp:ListItem Text="Semester 3" Value="Semester 3" />
                            <asp:ListItem Text="Short Semester" Value="Short Semester" />
                        </asp:DropDownList>
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Course Status</label>
                        <asp:DropDownList ID="ddlStatus" runat="server"
                            CssClass="form-select">
                            <asp:ListItem Text="Active" Value="1" />
                            <asp:ListItem Text="Inactive" Value="0" />
                        </asp:DropDownList>
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Fee Academic Period</label>
                        <asp:DropDownList ID="ddlFeeCalendar" runat="server"
                            CssClass="form-select"
                            AutoPostBack="true"
                            OnSelectedIndexChanged="ddlFeeCalendar_SelectedIndexChanged">
                        </asp:DropDownList>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Course Fee (RM)</label>
                        <asp:TextBox ID="txtCourseFee" runat="server"
                            CssClass="form-control"
                            Text="1900.00"
                            ReadOnly="true" />
                        <div class="mini-help mt-1">
                            Fixed standard fee: RM 1,900.00 per subject.
                        </div>
                    </div>

                    <div class="col-md-4 d-flex align-items-end">
                        <div class="form-check mb-2">
                            <asp:CheckBox ID="chkAllowInstalment" runat="server"
                                CssClass="form-check-input"
                                Checked="true" />
                            <label class="form-check-label ms-1" for="<%= chkAllowInstalment.ClientID %>">
                                Allow monthly / instalment payment
                            </label>
                        </div>
                    </div>

                    <div class="col-12 mt-2">

                        <asp:Button ID="btnAdd" runat="server"
                            Text="Add Course and Fee"
                            CssClass="btn btn-ios-primary"
                            OnClick="btnAdd_Click" />

                        <asp:Button ID="btnUpdate" runat="server"
                            Text="Update Course"
                            CssClass="btn btn-ios-warning ms-2"
                            OnClick="btnUpdate_Click" />

                        <asp:Button ID="btnDelete" runat="server"
                            Text="Deactivate Course"
                            CssClass="btn btn-ios-danger ms-2"
                            OnClick="btnDelete_Click"
                            OnClientClick="return confirm('Are you sure you want to deactivate this course? The course and its fee setup will be hidden from active lists.');" />

                        <asp:Button ID="btnClear" runat="server"
                            Text="Clear Form"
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
                <h5 class="fw-bold mb-1">Course List</h5>
                <div class="mini-help">
                    The fee column shows the fee configured for the currently selected Fee Academic Period. Select a course to edit or deactivate it.
                </div>
            </div>

            <div class="p-3">

                <div class="table-responsive">

                    <asp:GridView ID="gvCourses" runat="server"
                        CssClass="table table-bordered table-hover"
                        AutoGenerateColumns="False"
                        DataKeyNames="course_id"
                        GridLines="None"
                        OnSelectedIndexChanged="gvCourses_SelectedIndexChanged">

                        <Columns>
                            <asp:CommandField ShowSelectButton="True" SelectText="Edit" />

                            <asp:BoundField DataField="course_id" HeaderText="ID" />
                            <asp:BoundField DataField="programme_id" HeaderText="Programme ID" Visible="false" />
                            <asp:BoundField DataField="programme_name" HeaderText="Programme" />
                            <asp:BoundField DataField="course_name" HeaderText="Course Name" />
                            <asp:BoundField DataField="course_code" HeaderText="Course Code" />
                            <asp:BoundField DataField="credit_hours" HeaderText="Credits" />
                            <asp:BoundField DataField="semester" HeaderText="Course Semester" />
                            <asp:BoundField DataField="course_fee" HeaderText="Course Fee" DataFormatString="RM {0:0.00}" />
                            <asp:BoundField DataField="fee_status" HeaderText="Fee Setup" />
                            <asp:BoundField DataField="status_text" HeaderText="Status" />
                        </Columns>

                        <EmptyDataTemplate>
                            <div class="text-center text-muted p-3">
                                No courses found.
                            </div>
                        </EmptyDataTemplate>

                    </asp:GridView>

                </div>

            </div>

        </div>

    </div>

</form>
</body>
</html>
