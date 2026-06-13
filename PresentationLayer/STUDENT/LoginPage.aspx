<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="LoginPage.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.LoginPage" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Student Login</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <link href="../../Content/LoginTheme.css" rel="stylesheet" />
    <script src="../../Content/Theme.js"></script>

    <style>
        .login-card {
            background: rgba(255, 255, 255, .30);
            backdrop-filter: blur(34px) saturate(170%);
            -webkit-backdrop-filter: blur(34px) saturate(170%);
            border: 1px solid rgba(255, 255, 255, .60);
            box-shadow:
                inset 0 1px 0 rgba(255,255,255,.70),
                inset 0 -30px 70px rgba(37,99,235,.08),
                0 25px 60px rgba(15,23,42,.14);
        }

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
            height: 52px;
            padding-left: 58px !important;
            padding-right: 58px !important;
            border-radius: 20px !important;
            border: 1px solid rgba(255, 255, 255, .65);
            background:
                linear-gradient(
                    135deg,
                    rgba(255,255,255,.62),
                    rgba(255,255,255,.28)
                );
            backdrop-filter: blur(26px) saturate(180%);
            -webkit-backdrop-filter: blur(26px) saturate(180%);
            box-shadow:
                inset 0 1px 0 rgba(255,255,255,.85),
                inset 0 -14px 28px rgba(37,99,235,.09),
                inset 0 10px 24px rgba(255,255,255,.18),
                0 14px 28px rgba(15,23,42,.07);
            color: #0f172a;
            font-weight: 500;
            transition: .25s ease;
        }

        .liquid-input::placeholder {
            color: #94a3b8;
            font-weight: 500;
        }

        .liquid-input:focus {
            background:
                linear-gradient(
                    135deg,
                    rgba(255,255,255,.76),
                    rgba(255,255,255,.38)
                );
            border-color: rgba(37,99,235,.50);
            box-shadow:
                inset 0 1px 0 rgba(255,255,255,.95),
                inset 0 -16px 32px rgba(37,99,235,.12),
                0 0 0 4px rgba(37,99,235,.12),
                0 16px 30px rgba(37,99,235,.10);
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
            <i class="bi bi-mortarboard-fill"></i>
            STUDENT LOGIN
        </h3>

        <div class="login-subtitle">
            <i class="bi bi-building-fill me-1"></i>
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
                    placeholder="Enter student username" />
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
            Secure access for registered students only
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