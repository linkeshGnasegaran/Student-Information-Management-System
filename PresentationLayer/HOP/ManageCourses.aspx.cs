using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI.WebControls;

namespace Student_Information_Management_System.HOP
{
    public partial class ManageCourses : System.Web.UI.Page
    {
        private readonly string cs =
            ConfigurationManager.ConnectionStrings["UniversityDB"].ConnectionString;

        private const decimal StandardCourseFee = 1900.00M;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadProgrammes();
                LoadFeeCalendars();
                LoadCourses();
            }
        }

        // =====================================================
        // LOAD DROPDOWNS
        // =====================================================

        private void LoadProgrammes()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT programme_id, programme_name
                    FROM PROGRAMME
                    ORDER BY programme_name";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                DataTable dt = new DataTable();

                da.Fill(dt);

                ddlProgramme.DataSource = dt;
                ddlProgramme.DataTextField = "programme_name";
                ddlProgramme.DataValueField = "programme_id";
                ddlProgramme.DataBind();

                ddlProgramme.Items.Insert(
                    0,
                    new ListItem("-- Select Programme --", "")
                );
            }
        }

        private void LoadFeeCalendars()
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        calendar_id,
                        academic_year + ' - ' + semester +
                        CASE
                            WHEN status = 'Active' THEN ' (Active)'
                            ELSE ''
                        END AS period_name
                    FROM ACADEMIC_CALENDAR
                    WHERE academic_year IS NOT NULL
                    AND semester IS NOT NULL
                    ORDER BY
                        CASE WHEN status = 'Active' THEN 0 ELSE 1 END,
                        start_date DESC,
                        calendar_id DESC";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                DataTable dt = new DataTable();

                da.Fill(dt);

                ddlFeeCalendar.DataSource = dt;
                ddlFeeCalendar.DataTextField = "period_name";
                ddlFeeCalendar.DataValueField = "calendar_id";
                ddlFeeCalendar.DataBind();

                ddlFeeCalendar.Items.Insert(
                    0,
                    new ListItem("-- Select Fee Academic Period --", "")
                );
            }
        }

        private int GetSelectedFeeCalendarID()
        {
            int calendarID;

            return int.TryParse(
                ddlFeeCalendar.SelectedValue,
                out calendarID
            )
                ? calendarID
                : 0;
        }

        protected void ddlFeeCalendar_SelectedIndexChanged(
            object sender,
            EventArgs e)
        {
            LoadCourses();
        }

        // =====================================================
        // LOAD COURSE GRID
        // =====================================================

        private void LoadCourses()
        {
            int calendarID = GetSelectedFeeCalendarID();

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"
                    SELECT
                        c.course_id,
                        c.programme_id,
                        p.programme_name,
                        c.course_name,
                        c.course_code,
                        c.credit_hours,
                        c.semester,
                        cf.fee_amount AS course_fee,
                        CASE
                            WHEN cf.course_fee_id IS NULL
                                THEN 'Not Configured'
                            WHEN cf.is_active = 1
                                THEN 'Configured'
                            ELSE 'Inactive'
                        END AS fee_status,
                        CASE
                            WHEN c.is_active = 1 THEN 'Active'
                            ELSE 'Inactive'
                        END AS status_text
                    FROM COURSE c
                    INNER JOIN PROGRAMME p
                        ON c.programme_id = p.programme_id
                    LEFT JOIN COURSE_FEE cf
                        ON c.course_id = cf.course_id
                        AND cf.calendar_id = @calendar_id
                    ORDER BY c.course_id DESC";

                SqlDataAdapter da = new SqlDataAdapter(q, con);
                da.SelectCommand.Parameters.AddWithValue(
                    "@calendar_id",
                    calendarID
                );

                DataTable dt = new DataTable();
                da.Fill(dt);

                gvCourses.DataSource = dt;
                gvCourses.DataBind();
            }
        }

        // =====================================================
        // ADD COURSE + RM 1,900 COURSE FEE
        // =====================================================

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            int programmeID;
            int creditHours;
            int calendarID;
            decimal courseFee;
            string courseCode;

            if (!ValidateForm(
                out programmeID,
                out creditHours,
                out calendarID,
                out courseFee,
                out courseCode))
            {
                return;
            }

            if (CourseCodeExists(courseCode, 0))
            {
                ShowError(
                    "This course code already exists. Each course code must be unique."
                );
                return;
            }

            bool isActive = ddlStatus.SelectedValue == "1";

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    SqlCommand insertCourse = new SqlCommand(@"
                        INSERT INTO COURSE
                        (
                            programme_id,
                            course_name,
                            course_code,
                            credit_hours,
                            semester,
                            is_active
                        )
                        VALUES
                        (
                            @programme_id,
                            @course_name,
                            @course_code,
                            @credit_hours,
                            @semester,
                            @is_active
                        );

                        SELECT SCOPE_IDENTITY();", con, tx);

                    insertCourse.Parameters.AddWithValue(
                        "@programme_id",
                        programmeID
                    );

                    insertCourse.Parameters.AddWithValue(
                        "@course_name",
                        txtCourseName.Text.Trim()
                    );

                    insertCourse.Parameters.AddWithValue(
                        "@course_code",
                        courseCode
                    );

                    insertCourse.Parameters.AddWithValue(
                        "@credit_hours",
                        creditHours
                    );

                    insertCourse.Parameters.AddWithValue(
                        "@semester",
                        ddlSemester.SelectedValue
                    );

                    insertCourse.Parameters.AddWithValue(
                        "@is_active",
                        isActive
                    );

                    int courseID = Convert.ToInt32(
                        Convert.ToDecimal(
                            insertCourse.ExecuteScalar()
                        )
                    );

                    UpsertCourseFee(
                        con,
                        tx,
                        courseID,
                        calendarID,
                        courseFee,
                        isActive
                    );

                    tx.Commit();

                    Clear();
                    LoadCourses();

                    ShowSuccess(
                        "Course added successfully. RM " +
                        StandardCourseFee.ToString("0.00") +
                        " fee has been configured for the selected academic period."
                    );
                }
                catch (SqlException ex)
                {
                    tx.Rollback();

                    if (ex.Number == 2601 || ex.Number == 2627)
                    {
                        ShowError(
                            "This course code already exists. Use a different unique course code."
                        );
                    }
                    else
                    {
                        ShowError(
                            "Course could not be added: " + ex.Message
                        );
                    }
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError(
                        "Course could not be added: " + ex.Message
                    );
                }
            }
        }

        // =====================================================
        // UPDATE COURSE
        // =====================================================

        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            int courseID;
            int programmeID;
            int creditHours;
            int calendarID;
            decimal courseFee;
            string courseCode;

            if (!int.TryParse(hfCourseID.Value, out courseID))
            {
                ShowError("Please select a course first.");
                return;
            }

            if (!ValidateForm(
                out programmeID,
                out creditHours,
                out calendarID,
                out courseFee,
                out courseCode))
            {
                return;
            }

            if (CourseCodeExists(courseCode, courseID))
            {
                ShowError(
                    "Another course already uses this course code. Course codes cannot be repeated."
                );
                return;
            }

            bool isActive = ddlStatus.SelectedValue == "1";

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    SqlCommand updateCourse = new SqlCommand(@"
                        UPDATE COURSE
                        SET
                            programme_id = @programme_id,
                            course_name = @course_name,
                            course_code = @course_code,
                            credit_hours = @credit_hours,
                            semester = @semester,
                            is_active = @is_active
                        WHERE course_id = @course_id", con, tx);

                    updateCourse.Parameters.AddWithValue(
                        "@programme_id",
                        programmeID
                    );

                    updateCourse.Parameters.AddWithValue(
                        "@course_name",
                        txtCourseName.Text.Trim()
                    );

                    updateCourse.Parameters.AddWithValue(
                        "@course_code",
                        courseCode
                    );

                    updateCourse.Parameters.AddWithValue(
                        "@credit_hours",
                        creditHours
                    );

                    updateCourse.Parameters.AddWithValue(
                        "@semester",
                        ddlSemester.SelectedValue
                    );

                    updateCourse.Parameters.AddWithValue(
                        "@is_active",
                        isActive
                    );

                    updateCourse.Parameters.AddWithValue(
                        "@course_id",
                        courseID
                    );

                    updateCourse.ExecuteNonQuery();

                    UpsertCourseFee(
                        con,
                        tx,
                        courseID,
                        calendarID,
                        courseFee,
                        isActive
                    );

                    tx.Commit();

                    Clear();
                    LoadCourses();

                    ShowSuccess(
                        "Course updated successfully. The selected academic period has a RM " +
                        StandardCourseFee.ToString("0.00") +
                        " course fee configuration."
                    );
                }
                catch (SqlException ex)
                {
                    tx.Rollback();

                    if (ex.Number == 2601 || ex.Number == 2627)
                    {
                        ShowError(
                            "This course code already exists. Use a different unique course code."
                        );
                    }
                    else
                    {
                        ShowError(
                            "Course could not be updated: " + ex.Message
                        );
                    }
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError(
                        "Course could not be updated: " + ex.Message
                    );
                }
            }
        }

        // =====================================================
        // DEACTIVATE COURSE + COURSE FEE CONFIGURATIONS
        // =====================================================

        protected void btnDelete_Click(object sender, EventArgs e)
        {
            int courseID;

            if (!int.TryParse(hfCourseID.Value, out courseID))
            {
                ShowError("Please select a course first.");
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                SqlTransaction tx = con.BeginTransaction();

                try
                {
                    SqlCommand deactivateCourse = new SqlCommand(@"
                        UPDATE COURSE
                        SET is_active = 0
                        WHERE course_id = @course_id", con, tx);

                    deactivateCourse.Parameters.AddWithValue(
                        "@course_id",
                        courseID
                    );

                    deactivateCourse.ExecuteNonQuery();

                    SqlCommand deactivateFees = new SqlCommand(@"
                        UPDATE COURSE_FEE
                        SET is_active = 0,
                            updated_at = GETDATE()
                        WHERE course_id = @course_id", con, tx);

                    deactivateFees.Parameters.AddWithValue(
                        "@course_id",
                        courseID
                    );

                    deactivateFees.ExecuteNonQuery();

                    tx.Commit();

                    Clear();
                    LoadCourses();

                    ShowSuccess(
                        "Course deactivated successfully. Its active course fee configurations were also deactivated."
                    );
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    ShowError(
                        "Course could not be deactivated: " + ex.Message
                    );
                }
            }
        }

        // =====================================================
        // SELECT COURSE FOR EDITING
        // =====================================================

        protected void gvCourses_SelectedIndexChanged(
            object sender,
            EventArgs e)
        {
            if (gvCourses.SelectedRow == null)
            {
                return;
            }

            int courseID = Convert.ToInt32(
                gvCourses.DataKeys[
                    gvCourses.SelectedRow.RowIndex
                ].Value
            );

            hfCourseID.Value = courseID.ToString();

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT
                        programme_id,
                        course_name,
                        course_code,
                        credit_hours,
                        semester,
                        is_active
                    FROM COURSE
                    WHERE course_id = @course_id", con);

                cmd.Parameters.AddWithValue(
                    "@course_id",
                    courseID
                );

                con.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (dr.Read())
                    {
                        string programmeID =
                            dr["programme_id"].ToString();

                        if (ddlProgramme.Items.FindByValue(
                            programmeID
                        ) != null)
                        {
                            ddlProgramme.SelectedValue =
                                programmeID;
                        }

                        txtCourseName.Text =
                            dr["course_name"].ToString();

                        txtCourseCode.Text =
                            dr["course_code"].ToString();

                        txtCreditHours.Text =
                            dr["credit_hours"].ToString();

                        string semester =
                            dr["semester"].ToString();

                        if (ddlSemester.Items.FindByValue(
                            semester
                        ) != null)
                        {
                            ddlSemester.SelectedValue =
                                semester;
                        }

                        ddlStatus.SelectedValue =
                            Convert.ToBoolean(
                                dr["is_active"]
                            )
                                ? "1"
                                : "0";
                    }
                }
            }

            LoadSelectedCourseFee(courseID);

            ShowInfo(
                "Course selected. You can update the course or set its RM 1,900.00 fee for the selected academic period."
            );
        }

        private void LoadSelectedCourseFee(int courseID)
        {
            txtCourseFee.Text =
                StandardCourseFee.ToString("0.00");

            chkAllowInstalment.Checked = true;

            int calendarID = GetSelectedFeeCalendarID();

            if (calendarID <= 0)
            {
                return;
            }

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT
                        fee_amount,
                        instalment_allowed
                    FROM COURSE_FEE
                    WHERE course_id = @course_id
                    AND calendar_id = @calendar_id", con);

                cmd.Parameters.AddWithValue(
                    "@course_id",
                    courseID
                );

                cmd.Parameters.AddWithValue(
                    "@calendar_id",
                    calendarID
                );

                con.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (dr.Read())
                    {
                        txtCourseFee.Text =
                            Convert.ToDecimal(
                                dr["fee_amount"]
                            ).ToString("0.00");

                        chkAllowInstalment.Checked =
                            Convert.ToBoolean(
                                dr["instalment_allowed"]
                            );
                    }
                }
            }
        }

        // =====================================================
        // COURSE FEE INSERT / UPDATE
        // =====================================================

        private void UpsertCourseFee(
            SqlConnection con,
            SqlTransaction tx,
            int courseID,
            int calendarID,
            decimal courseFee,
            bool isActive)
        {
            SqlCommand cmd = new SqlCommand(@"
                IF EXISTS
                (
                    SELECT 1
                    FROM COURSE_FEE
                    WHERE course_id = @course_id
                    AND calendar_id = @calendar_id
                )
                BEGIN
                    UPDATE COURSE_FEE
                    SET
                        fee_amount = @fee_amount,
                        instalment_allowed = @instalment_allowed,
                        minimum_instalment_amount = 0.00,
                        is_active = @is_active,
                        updated_at = GETDATE()
                    WHERE course_id = @course_id
                    AND calendar_id = @calendar_id;
                END
                ELSE
                BEGIN
                    INSERT INTO COURSE_FEE
                    (
                        course_id,
                        calendar_id,
                        fee_amount,
                        due_date,
                        instalment_allowed,
                        minimum_instalment_amount,
                        is_active,
                        created_at
                    )
                    VALUES
                    (
                        @course_id,
                        @calendar_id,
                        @fee_amount,
                        NULL,
                        @instalment_allowed,
                        0.00,
                        @is_active,
                        GETDATE()
                    );
                END", con, tx);

            cmd.Parameters.AddWithValue("@course_id", courseID);
            cmd.Parameters.AddWithValue("@calendar_id", calendarID);

            SqlParameter feeParameter = cmd.Parameters.Add(
                "@fee_amount",
                SqlDbType.Decimal
            );

            feeParameter.Precision = 10;
            feeParameter.Scale = 2;
            feeParameter.Value = courseFee;

            cmd.Parameters.AddWithValue(
                "@instalment_allowed",
                chkAllowInstalment.Checked
            );

            cmd.Parameters.AddWithValue(
                "@is_active",
                isActive
            );

            cmd.ExecuteNonQuery();
        }

        // =====================================================
        // VALIDATION
        // =====================================================

        private bool ValidateForm(
            out int programmeID,
            out int creditHours,
            out int calendarID,
            out decimal courseFee,
            out string courseCode)
        {
            programmeID = 0;
            creditHours = 0;
            calendarID = 0;
            courseFee = 0;
            courseCode = "";

            if (!int.TryParse(
                ddlProgramme.SelectedValue,
                out programmeID))
            {
                ShowError("Please select a programme.");
                return false;
            }

            if (string.IsNullOrWhiteSpace(
                txtCourseName.Text))
            {
                ShowError("Please enter a course name.");
                return false;
            }

            if (txtCourseName.Text.Trim().Length > 100)
            {
                ShowError("Course name cannot exceed 100 characters.");
                return false;
            }

            courseCode = NormaliseCourseCode(
                txtCourseCode.Text
            );

            txtCourseCode.Text = courseCode;

            if (string.IsNullOrWhiteSpace(courseCode))
            {
                ShowError("Please enter a course code.");
                return false;
            }

            if (courseCode.Length < 3 ||
                courseCode.Length > 20)
            {
                ShowError(
                    "Course code must contain between 3 and 20 characters."
                );
                return false;
            }

            if (!HasValidCourseCodeCharacters(courseCode))
            {
                ShowError(
                    "Course code can contain only letters, numbers and hyphen."
                );
                return false;
            }

            if (!int.TryParse(
                txtCreditHours.Text.Trim(),
                out creditHours))
            {
                ShowError(
                    "Credit hours must be a valid whole number."
                );
                return false;
            }

            if (creditHours < 1 || creditHours > 6)
            {
                ShowError(
                    "Credit hours must be between 1 and 6."
                );
                return false;
            }

            calendarID = GetSelectedFeeCalendarID();

            if (calendarID <= 0)
            {
                ShowError(
                    "Please select the academic period for the course fee."
                );
                return false;
            }

            if (!decimal.TryParse(
                txtCourseFee.Text.Trim(),
                NumberStyles.Number,
                CultureInfo.InvariantCulture,
                out courseFee))
            {
                ShowError(
                    "Course fee must be a valid amount."
                );
                return false;
            }

            if (courseFee != StandardCourseFee)
            {
                ShowError(
                    "Course fee is fixed at RM " +
                    StandardCourseFee.ToString("0.00") +
                    " per subject."
                );
                return false;
            }

            return true;
        }

        private string NormaliseCourseCode(string input)
        {
            if (string.IsNullOrWhiteSpace(input))
            {
                return "";
            }

            return input
                .Trim()
                .Replace(" ", "")
                .ToUpperInvariant();
        }

        private bool HasValidCourseCodeCharacters(string courseCode)
        {
            foreach (char character in courseCode)
            {
                if (!char.IsLetterOrDigit(character) &&
                    character != '-')
                {
                    return false;
                }
            }

            return true;
        }

        private bool CourseCodeExists(
            string courseCode,
            int currentCourseID)
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM COURSE
                    WHERE UPPER(
                        REPLACE(
                            LTRIM(RTRIM(course_code)),
                            ' ',
                            ''
                        )
                    ) = @course_code
                    AND course_id <> @course_id", con);

                cmd.Parameters.AddWithValue(
                    "@course_code",
                    courseCode
                );

                cmd.Parameters.AddWithValue(
                    "@course_id",
                    currentCourseID
                );

                con.Open();

                return Convert.ToInt32(
                    cmd.ExecuteScalar()
                ) > 0;
            }
        }

        // =====================================================
        // FORM HELPERS
        // =====================================================

        protected void btnClear_Click(object sender, EventArgs e)
        {
            Clear();
            lblMessage.Text = "";
        }

        private void Clear()
        {
            hfCourseID.Value = "";

            if (ddlProgramme.Items.Count > 0)
            {
                ddlProgramme.SelectedIndex = 0;
            }

            txtCourseName.Text = "";
            txtCourseCode.Text = "";
            txtCreditHours.Text = "";
            txtCourseFee.Text =
                StandardCourseFee.ToString("0.00");

            chkAllowInstalment.Checked = true;

            if (ddlSemester.Items.Count > 0)
            {
                ddlSemester.SelectedIndex = 0;
            }

            if (ddlStatus.Items.Count > 0)
            {
                ddlStatus.SelectedIndex = 0;
            }
        }

        private void ShowError(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "text-danger fw-bold";
        }

        private void ShowSuccess(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "text-success fw-bold";
        }

        private void ShowInfo(string message)
        {
            lblMessage.Text = message;
            lblMessage.CssClass = "text-primary fw-bold";
        }
    }
}
