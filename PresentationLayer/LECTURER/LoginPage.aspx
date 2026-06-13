<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="LoginPage.aspx.cs"
    Inherits="Student_Information_Management_System.Lecturer.LoginPage" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Lecturer Login</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/LoginTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="../../Content/LoginTheme.css" rel="stylesheet" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>

    <style>
        .login-title i {
            color: #2563eb;
            margin-right: 8px;
        }

        .login-subtitle i,
        .login-footer i,
        .login-link i,
        .form-label i {
            color: #2563eb;
        }

        .liquid-field {
            position: relative;
        }

        .liquid-field .field-icon {
            position: absolute;
            left: 20px;
            top: 50%;
            transform: translateY(-50%);
            color: #2563eb;
            font-size: 17px;
            z-index: 3;
            pointer-events: none;
        }

        .liquid-input {
            height: 50px;
            padding-left: 58px !important;
            padding-right: 58px !important;
            border-radius: 18px !important;
            border: 1px solid rgba(255, 255, 255, .55);
            background: rgba(255, 255, 255, .38);
            backdrop-filter: blur(22px);
            -webkit-backdrop-filter: blur(22px);
            box-shadow:
                inset 0 1px 0 rgba(255,255,255,.65),
                inset 0 -10px 24px rgba(37,99,235,.06),
                0 10px 24px rgba(15,23,42,.06);
            color: #0f172a;
            font-weight: 500;
        }

        .liquid-input::placeholder {
            color: #94a3b8;
            font-weight: 500;
        }

        .liquid-input:focus {
            background: rgba(255, 255, 255, .52);
            border-color: rgba(37,99,235,.45);
            box-shadow:
                inset 0 1px 0 rgba(255,255,255,.75),
                inset 0 -12px 24px rgba(37,99,235,.08),
                0 0 0 4px rgba(37,99,235,.10);
            outline: none;
        }

        .password-eye {
            position: absolute;
            right: 20px;
            top: 50%;
            transform: translateY(-50%);
            border: none;
            background: transparent;
            color: #2563eb;
            font-size: 18px;
            padding: 0;
            cursor: pointer;
            z-index: 4;
            line-height: 1;
        }

        .password-eye:hover {
            color: #1d4ed8;
        }

        .login-link {
            text-decoration: none;
            font-weight: 600;
            color: #2563eb;
        }

        .login-link:hover {
            text-decoration: underline;
        }
    </style>
</head>

<body>
<form id="form1" runat="server">

    <div class="login-card">

        <h3 class="login-title">
            <i class="bi bi-person-workspace"></i>
            LECTURER LOGIN
        </h3>

        <div class="login-subtitle">
            <i class="bi bi-mortarboard-fill me-1"></i>
            Student Information Management System
        </div>

        <div class="mb-3">
            <label class="form-label fw-semibold">
                <i class="bi bi-person-fill me-1"></i>
                Username
            </label>

            <div class="liquid-field">
                <i class="bi bi-person-badge-fill field-icon"></i>

                <asp:TextBox ID="txtUsername" runat="server"
                    CssClass="form-control liquid-input"
                    placeholder="Enter lecturer username" />
            </div>
        </div>

        <div class="mb-3">
            <label class="form-label fw-semibold">
                <i class="bi bi-lock-fill me-1"></i>
                Password
            </label>

            <div class="liquid-field">
                <i class="bi bi-shield-lock-fill field-icon"></i>

                <asp:TextBox ID="txtPassword" runat="server"
                    ClientIDMode="Static"
                    CssClass="form-control liquid-input"
                    TextMode="Password"
                    placeholder="Enter password" />

                <button type="button"
                    class="password-eye"
                    onclick="togglePassword()"
                    title="Show password">
                    <i id="togglePasswordIcon" class="bi bi-eye-fill"></i>
                </button>
            </div>
        </div>

        <asp:Button ID="btnLogin" runat="server"
            Text="Login"
            CssClass="btn-login"
            OnClick="btnLogin_Click" />

        <asp:Label ID="lblMessage" runat="server"
            CssClass="d-block text-danger text-center mt-3 fw-bold" />

        <div class="text-center mt-3">
            <a href="ResendVerification.aspx" class="login-link">
                <i class="bi bi-envelope-arrow-up-fill me-1"></i>
                Resend Verification Email
            </a>
        </div>

        <div class="text-center mt-2">
            <a href="ForgotPassword.aspx" class="login-link">
                <i class="bi bi-key-fill me-1"></i>
                Forgot Password?
            </a>
        </div>

        <div class="login-footer">
            <i class="bi bi-shield-check"></i>
            Secure access for registered lecturers only
        </div>

    </div>

    <script>
        function togglePassword() {
            var passwordBox = document.getElementById("txtPassword");
            var icon = document.getElementById("togglePasswordIcon");

            if (passwordBox.type === "password") {
                passwordBox.type = "text";
                icon.classList.remove("bi-eye-fill");
                icon.classList.add("bi-eye-slash-fill");
            } else {
                passwordBox.type = "password";
                icon.classList.remove("bi-eye-slash-fill");
                icon.classList.add("bi-eye-fill");
            }
        }
    </script>

</form>
</body>
</html>