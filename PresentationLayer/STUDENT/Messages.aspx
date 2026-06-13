<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="Messages.aspx.cs"
    Inherits="Student_Information_Management_System.STUDENT.Messages" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Student Messages</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="../../Content/SIMSTheme.css" rel="stylesheet" />
    <link href="../../Content/DarkTheme.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />

    <script src="../../Content/Theme.js"></script>

    <style>
        .chat-shell {
            height: 720px;
            border-radius: 28px;
            overflow: hidden;
            background: rgba(255,255,255,.20);
            border: 1px solid rgba(255,255,255,.45);
            backdrop-filter: blur(35px);
        }

        .contact-panel {
            height: 720px;
            overflow-y: auto;
            border-right: 1px solid rgba(255,255,255,.35);
            padding: 18px;
        }

        .chat-panel {
            height: 720px;
            display: flex;
            flex-direction: column;
        }

        .chat-header {
            padding: 18px 22px;
            border-bottom: 1px solid rgba(255,255,255,.35);
            background: rgba(255,255,255,.20);
        }

        .chat-body {
            flex: 1;
            padding: 22px;
            overflow-y: auto;
            background:
                radial-gradient(circle at top left, rgba(37,99,235,.08), transparent 30%),
                radial-gradient(circle at bottom right, rgba(34,211,238,.08), transparent 35%);
        }

        .chat-footer {
            padding: 16px;
            border-top: 1px solid rgba(255,255,255,.35);
            background: rgba(255,255,255,.20);
        }

        .contact-card {
            padding: 14px;
            border-radius: 20px;
            margin-bottom: 10px;
            background: rgba(255,255,255,.25);
            border: 1px solid rgba(255,255,255,.35);
            cursor: pointer;
            transition: all .25s ease;
        }

        .contact-card:hover {
            background: rgba(37,99,235,.10);
            transform: translateX(4px);
        }

        .avatar {
            width: 46px;
            height: 46px;
            border-radius: 50%;
            background: linear-gradient(135deg,#2563eb,#22d3ee);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 900;
        }

        .bubble {
            max-width: 70%;
            padding: 12px 16px;
            margin-bottom: 12px;
            border-radius: 20px;
            font-weight: 600;
            line-height: 1.45;
            word-wrap: break-word;
        }

        .bubble-me {
            margin-left: auto;
            background: linear-gradient(135deg,#2563eb,#22d3ee);
            color: white;
            border-bottom-right-radius: 5px;
        }

        .bubble-other {
            margin-right: auto;
            background: rgba(255,255,255,.65);
            color: #0f172a;
            border-bottom-left-radius: 5px;
        }

        .bubble-time {
            font-size: 11px;
            opacity: .85;
            margin-top: 5px;
        }

        .message-actions {
            margin-top: 8px;
            display: flex;
            gap: 6px;
            justify-content: flex-end;
        }

        .message-actions button {
            font-size: 11px;
            padding: 3px 8px;
            border-radius: 999px;
        }

        .message-status {
            font-size: 11px;
            opacity: .9;
        }

        .message-lock {
            font-size: 11px;
            opacity: .75;
            margin-top: 5px;
        }

        .deleted-message {
            font-style: italic;
            opacity: .85;
        }

        .edited-label {
            font-size: 11px;
            opacity: .75;
        }

        .edit-mode-note {
            border-radius: 18px;
            background: linear-gradient(135deg, rgba(37,99,235,.15), rgba(34,211,238,.12));
            border: 1px solid rgba(37,99,235,.25);
            padding: 12px 14px;
            font-weight: 700;
            color: #0f172a;
            box-shadow: 0 10px 24px rgba(37,99,235,.10);
        }

        .edit-mode-note i {
            color: #2563eb;
        }

        .emoji-bar span {
            cursor: pointer;
            font-size: 22px;
            margin-right: 9px;
            transition: .2s;
        }

        .emoji-bar span:hover {
            transform: scale(1.25);
        }

        .online-dot {
            width: 10px;
            height: 10px;
            background: #22c55e;
            border-radius: 50%;
            display: inline-block;
            margin-right: 6px;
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

        .sidebar a i,
        .hero-card i,
        .contact-panel h5 i {
            color: #2563eb;
        }

        body[data-theme="dark"] .chat-shell {
            background: #1e1e1e !important;
            border-color: #333333 !important;
        }

        body[data-theme="dark"] .contact-panel {
            background: #181818 !important;
            border-right-color: #333333 !important;
        }

        body[data-theme="dark"] .chat-header,
        body[data-theme="dark"] .chat-footer {
            background: #1b1b1b !important;
            border-color: #333333 !important;
        }

        body[data-theme="dark"] .chat-body {
            background:
                radial-gradient(circle at top left, rgba(37,99,235,.12), transparent 30%),
                radial-gradient(circle at bottom right, rgba(34,211,238,.10), transparent 35%),
                #121212 !important;
        }

        body[data-theme="dark"] .contact-card {
            background: #242424 !important;
            border-color: #333333 !important;
            color: #ffffff !important;
        }

        body[data-theme="dark"] .contact-card:hover {
            background: #2b2b2b !important;
        }

        body[data-theme="dark"] .bubble-other {
            background: #2b2b2b !important;
            color: #ffffff !important;
            border: 1px solid #444444 !important;
        }

        body[data-theme="dark"] .edit-mode-note {
            background: #242424 !important;
            border-color: #444444 !important;
            color: #ffffff !important;
            box-shadow: none !important;
        }

        body[data-theme="dark"] .text-dark {
            color: #ffffff !important;
        }

        body[data-theme="dark"] .mini-help {
            color: #d1d5db !important;
        }
    </style>

    <script>
        function addEmoji(e) {
            var box = document.getElementById('<%= txtMessage.ClientID %>');
            box.value += e;
            box.focus();
        }
    </script>
</head>

<body>
<form id="form1" runat="server">

    <nav class="navbar topbar px-4 py-3">

        <span class="navbar-brand fw-bold text-dark">
            <span class="blue-dot"></span>SIMS Student Portal
        </span>

        <div class="d-flex gap-2">

            <span class="topbar-button-wrap">
                <i class="bi bi-grid-1x2-fill"></i>
                <a href="StudentDashboard.aspx"
                   class="btn btn-ios-light btn-sm topbar-icon-button">
                    Dashboard
                </a>
            </span>

            <span class="topbar-button-wrap">
                <i class="bi bi-bell-fill"></i>
                <a href="Notifications.aspx"
                   class="btn btn-ios-light btn-sm topbar-icon-button">
                    Notifications
                </a>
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

            <div class="col-md-2 sidebar p-3">

                <div class="section-title">Student</div>

                <a href="StudentDashboard.aspx">
                    <i class="bi bi-grid-1x2-fill me-2"></i>Dashboard
                </a>

                <a href="MyProfile.aspx">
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

                <a href="Messages.aspx" class="active">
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
                        <i class="bi bi-chat-dots-fill me-1"></i>
                        Student Messaging
                    </span>

                    <h2 class="fw-bold mt-3 mb-1">Messages</h2>

                    <p class="text-muted mb-0">
                        Chat with lecturers, students and HOP using SIMS secure messaging.
                    </p>
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="d-block text-center fw-bold mb-3" />

                <div class="chat-shell row g-0">

                    <div class="col-md-4 contact-panel">

                        <h5 class="fw-bold mb-3">
                            <i class="bi bi-people-fill me-2 text-primary"></i>
                            Contacts
                        </h5>

                        <asp:TextBox ID="txtSearchUser" runat="server"
                            CssClass="form-control mb-3"
                            placeholder="Search student, lecturer or HOP..." />

                        <asp:Button ID="btnSearchUser" runat="server"
                            Text="Search"
                            CssClass="btn btn-ios-primary w-100 mb-3"
                            OnClick="btnSearchUser_Click" />

                        <asp:Repeater ID="rptContacts" runat="server"
                            OnItemCommand="rptContacts_ItemCommand">

                            <ItemTemplate>

                                <asp:LinkButton ID="lnkContact" runat="server"
                                    CssClass="text-decoration-none text-dark"
                                    CommandName="OpenChat"
                                    CommandArgument='<%# Eval("user_id") %>'>

                                    <div class="contact-card">

                                        <div class="d-flex align-items-center gap-3">

                                            <div class="avatar">
                                                <%# Eval("display_name").ToString().Substring(0,1).ToUpper() %>
                                            </div>

                                            <div>
                                                <div class="fw-bold">
                                                    <%# Eval("display_name") %>
                                                </div>

                                                <div class="mini-help">
                                                    <%# Eval("role") %>
                                                </div>
                                            </div>

                                        </div>

                                    </div>

                                </asp:LinkButton>

                            </ItemTemplate>

                        </asp:Repeater>

                    </div>

                    <div class="col-md-8 chat-panel">

                        <div class="chat-header">

                            <div class="d-flex justify-content-between align-items-center">

                                <div>
                                    <h5 class="fw-bold mb-1">
                                        <asp:Label ID="lblChatName" runat="server" Text="Select a contact" />
                                    </h5>

                                    <div class="mini-help">
                                        <span class="online-dot"></span>
                                        <asp:Label ID="lblChatRole" runat="server" Text="No active chat" />
                                    </div>
                                </div>

                                <asp:HiddenField ID="hfReceiverID" runat="server" />
                                <asp:HiddenField ID="hfEditMessageID" runat="server" />

                            </div>

                        </div>

                        <div class="chat-body">
                            <asp:Literal ID="litChat" runat="server" />
                        </div>

                        <div class="chat-footer">

                            <asp:Panel ID="pnlEditMode" runat="server"
                                Visible="false"
                                CssClass="edit-mode-note mb-2 d-flex justify-content-between align-items-center">

                                <span>
                                    <i class="bi bi-pencil-square me-1"></i>
                                    Editing message. Only messages below 5 minutes can be changed.
                                </span>

                                <asp:Button ID="btnCancelEdit" runat="server"
                                    Text="Cancel"
                                    CssClass="btn btn-sm btn-outline-secondary"
                                    OnClick="btnCancelEdit_Click" />

                            </asp:Panel>

                            <div class="emoji-bar mb-2">
                                <span onclick="addEmoji('😀')">😀</span>
                                <span onclick="addEmoji('😂')">😂</span>
                                <span onclick="addEmoji('❤️')">❤️</span>
                                <span onclick="addEmoji('👍')">👍</span>
                                <span onclick="addEmoji('🙏')">🙏</span>
                                <span onclick="addEmoji('🎓')">🎓</span>
                                <span onclick="addEmoji('📚')">📚</span>
                                <span onclick="addEmoji('✅')">✅</span>
                                <span onclick="addEmoji('⚠️')">⚠️</span>
                            </div>

                            <div class="row g-2">

                                <div class="col-md-10">
                                    <asp:TextBox ID="txtMessage" runat="server"
                                        CssClass="form-control"
                                        placeholder="Type a message..."
                                        TextMode="MultiLine"
                                        Rows="2" />
                                </div>

                                <div class="col-md-2">
                                    <asp:Button ID="btnSend" runat="server"
                                        Text="Send"
                                        CssClass="btn btn-ios-primary w-100 h-100"
                                        OnClick="btnSend_Click" />
                                </div>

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