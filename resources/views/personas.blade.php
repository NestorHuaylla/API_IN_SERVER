<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Personas API</title>
    <style>
        :root {
            color-scheme: light;
            --bg: #090d14;
            --surface: rgba(20, 27, 39, .82);
            --surface-2: rgba(255, 255, 255, .06);
            --surface-3: rgba(255, 255, 255, .1);
            --ink: #f6f8fb;
            --ink-soft: #d8e0ea;
            --muted: #97a6b8;
            --line: rgba(255, 255, 255, .12);
            --primary: #1fe3bb;
            --primary-2: #0fb18e;
            --accent: #ffb84d;
            --accent-2: #ff6b6b;
            --accent-soft: rgba(255, 184, 77, .16);
            --info: #55a6ff;
            --info-soft: rgba(85, 166, 255, .15);
            --danger: #ff5f73;
            --danger-soft: rgba(255, 95, 115, .14);
            --success-soft: rgba(31, 227, 187, .13);
            --sidebar: rgba(12, 18, 28, .84);
            --sidebar-2: rgba(255, 255, 255, .08);
            --glow-primary: 0 0 34px rgba(31, 227, 187, .22);
            --glow-accent: 0 0 34px rgba(255, 184, 77, .2);
            --shadow: 0 22px 70px rgba(0, 0, 0, .35);
            --shadow-soft: 0 12px 34px rgba(0, 0, 0, .24);
            --radius: 8px;
        }

        * {
            box-sizing: border-box;
        }

        html {
            min-width: 320px;
        }

        body {
            margin: 0;
            min-height: 100vh;
            background:
                linear-gradient(115deg, rgba(31, 227, 187, .18), transparent 31%),
                linear-gradient(245deg, rgba(255, 107, 107, .2), transparent 34%),
                linear-gradient(180deg, #101726 0%, #080b11 52%, #0d1118 100%);
            color: var(--ink);
            font-family: Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Arial, sans-serif;
            letter-spacing: 0;
            overflow-x: hidden;
        }

        body::before {
            content: "";
            position: fixed;
            inset: 0;
            z-index: -2;
            background-image:
                linear-gradient(rgba(255, 255, 255, .045) 1px, transparent 1px),
                linear-gradient(90deg, rgba(255, 255, 255, .045) 1px, transparent 1px);
            background-size: 42px 42px;
            mask-image: linear-gradient(180deg, rgba(0, 0, 0, .8), transparent 78%);
        }

        body::after {
            content: "";
            position: fixed;
            inset: 0;
            z-index: -1;
            background: linear-gradient(90deg, rgba(31, 227, 187, .08), rgba(85, 166, 255, .08), rgba(255, 184, 77, .08));
            opacity: .7;
            animation: atmosphere 12s ease-in-out infinite alternate;
            pointer-events: none;
        }

        button,
        input {
            font: inherit;
        }

        button {
            border: 0;
            cursor: pointer;
        }

        input {
            width: 100%;
            min-height: 44px;
            border: 1px solid var(--line);
            border-radius: 7px;
            padding: 10px 12px;
            color: var(--ink);
            background: rgba(255, 255, 255, .08);
            outline: none;
            transition: border-color .18s ease, box-shadow .18s ease, background .18s ease;
        }

        input:focus {
            border-color: var(--primary);
            background: rgba(255, 255, 255, .12);
            box-shadow: 0 0 0 3px rgba(31, 227, 187, .16), var(--glow-primary);
        }

        label {
            display: grid;
            gap: 7px;
            color: var(--ink-soft);
            font-size: 13px;
            font-weight: 700;
        }

        svg {
            display: block;
            width: 18px;
            height: 18px;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
            fill: none;
            flex: 0 0 auto;
        }

        .app-shell {
            display: grid;
            grid-template-columns: 300px minmax(0, 1fr);
            min-height: 100vh;
        }

        .sidebar {
            position: sticky;
            top: 0;
            height: 100vh;
            background:
                linear-gradient(180deg, rgba(255, 255, 255, .08), transparent 36%),
                var(--sidebar);
            color: #ffffff;
            padding: 24px;
            display: grid;
            grid-template-rows: auto auto 1fr auto;
            gap: 22px;
            overflow-y: auto;
            border-right: 1px solid rgba(255, 255, 255, .12);
            box-shadow: 18px 0 70px rgba(0, 0, 0, .24);
            backdrop-filter: blur(20px);
        }

        .brand {
            display: flex;
            gap: 12px;
            align-items: center;
        }

        .brand-mark {
            width: 42px;
            height: 42px;
            border-radius: 8px;
            background: linear-gradient(135deg, var(--primary), var(--info) 55%, var(--accent));
            color: #071016;
            display: grid;
            place-items: center;
            font-weight: 900;
            letter-spacing: 0;
            box-shadow: var(--glow-primary);
        }

        .brand h1 {
            margin: 0;
            font-size: 20px;
            line-height: 1.15;
        }

        .brand span {
            display: block;
            margin-top: 3px;
            color: #b8c4d0;
            font-size: 13px;
            font-weight: 500;
        }

        .auth-card,
        .session-card,
        .api-card {
            border: 1px solid rgba(255, 255, 255, .14);
            background:
                linear-gradient(180deg, rgba(255, 255, 255, .1), rgba(255, 255, 255, .045));
            border-radius: var(--radius);
            box-shadow: var(--shadow-soft);
            backdrop-filter: blur(18px);
        }

        .auth-card {
            padding: 14px;
        }

        .tabs {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 7px;
            padding: 4px;
            margin-bottom: 14px;
            background: rgba(255, 255, 255, .08);
            border-radius: 8px;
        }

        .tab {
            min-height: 38px;
            border-radius: 6px;
            background: transparent;
            color: #d8e1ea;
            font-weight: 800;
        }

        .tab.active {
            background: linear-gradient(135deg, var(--primary), var(--info));
            color: #061015;
            box-shadow: var(--glow-primary);
        }

        .side-form {
            display: grid;
            gap: 12px;
        }

        .side-form label {
            color: #e9eef3;
        }

        .side-form input {
            border-color: rgba(255, 255, 255, .14);
            background: rgba(255, 255, 255, .08);
            color: #ffffff;
        }

        .side-form input::placeholder {
            color: #aebdca;
        }

        .session-card {
            padding: 16px;
            display: grid;
            gap: 14px;
        }

        .session-user {
            display: flex;
            gap: 12px;
            align-items: center;
        }

        .avatar {
            width: 42px;
            height: 42px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--accent), var(--accent-2));
            color: #180b08;
            display: grid;
            place-items: center;
            font-weight: 900;
            box-shadow: var(--glow-accent);
        }

        .session-user strong {
            display: block;
            max-width: 175px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .session-user span {
            color: #b8c4d0;
            display: block;
            font-size: 12px;
            margin-top: 3px;
            max-width: 175px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .token-preview {
            min-height: 70px;
            color: #d7e1ea;
            background: rgba(255, 255, 255, .08);
            border: 1px solid rgba(255, 255, 255, .12);
            border-radius: 7px;
            padding: 10px;
            font-family: Consolas, "Courier New", monospace;
            font-size: 12px;
            line-height: 1.45;
            overflow-wrap: anywhere;
        }

        .api-card {
            padding: 16px;
            align-self: end;
        }

        .api-card h2 {
            margin: 0 0 12px;
            font-size: 13px;
            color: #e8eef4;
        }

        .endpoint-list {
            display: grid;
            gap: 8px;
        }

        .endpoint {
            display: flex;
            justify-content: space-between;
            gap: 10px;
            color: #c4d0dc;
            font-size: 12px;
        }

        .method {
            min-width: 48px;
            color: #ffffff;
            font-weight: 900;
        }

        .main {
            min-width: 0;
            padding: 28px;
            display: grid;
            gap: 20px;
            align-content: start;
            animation: enterUp .65s ease both;
        }

        .topbar {
            display: grid;
            grid-template-columns: minmax(0, 1fr) auto;
            gap: 18px;
            align-items: start;
        }

        .eyebrow {
            margin: 0 0 6px;
            color: var(--primary);
            font-size: 12px;
            font-weight: 900;
            text-transform: uppercase;
        }

        .topbar h2 {
            margin: 0;
            font-size: clamp(26px, 4vw, 42px);
            line-height: 1.05;
            letter-spacing: 0;
            background: linear-gradient(90deg, #ffffff, #b9fff0 35%, #ffd68a 72%, #ff9aa6);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
        }

        .topbar p {
            margin: 10px 0 0;
            max-width: 760px;
            color: var(--muted);
            line-height: 1.55;
        }

        .top-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            justify-content: flex-end;
        }

        .btn {
            min-height: 42px;
            border-radius: 7px;
            padding: 10px 14px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            background: linear-gradient(135deg, var(--primary), var(--info));
            color: #061015;
            font-weight: 850;
            transition: transform .16s ease, background .16s ease, box-shadow .16s ease;
            box-shadow: 0 10px 28px rgba(31, 227, 187, .18);
        }

        .btn:hover {
            background: linear-gradient(135deg, #45f7d1, #72b8ff);
            box-shadow: var(--glow-primary);
            transform: translateY(-1px);
        }

        .btn:active {
            transform: translateY(0);
        }

        .btn.secondary {
            color: var(--ink);
            background: rgba(255, 255, 255, .08);
            border: 1px solid var(--line);
        }

        .btn.secondary:hover {
            background: rgba(255, 255, 255, .14);
        }

        .btn.warning {
            color: #170f03;
            background: linear-gradient(135deg, var(--accent), #ffdf7a);
            box-shadow: var(--glow-accent);
        }

        .btn.danger {
            background: var(--danger);
        }

        .btn.danger:hover {
            background: #8f1c14;
        }

        .btn.ghost {
            color: #ffffff;
            background: transparent;
            border: 1px solid rgba(255, 255, 255, .18);
        }

        .icon-btn {
            width: 38px;
            height: 38px;
            border-radius: 7px;
            display: inline-grid;
            place-items: center;
            color: var(--ink-soft);
            background: rgba(255, 255, 255, .08);
            border: 1px solid var(--line);
            transition: transform .16s ease, color .16s ease, background .16s ease, box-shadow .16s ease;
        }

        .icon-btn:hover {
            color: var(--primary);
            border-color: rgba(14, 124, 102, .35);
            background: var(--success-soft);
            box-shadow: var(--glow-primary);
            transform: translateY(-1px);
        }

        .icon-btn.danger:hover {
            color: var(--danger);
            border-color: #f3b4ac;
            background: var(--danger-soft);
        }

        .status {
            min-height: 46px;
            border-radius: var(--radius);
            padding: 12px 14px;
            display: none;
            align-items: center;
            gap: 10px;
            background: var(--success-soft);
            color: #bbfff0;
            border: 1px solid rgba(31, 227, 187, .32);
            box-shadow: var(--shadow-soft);
            backdrop-filter: blur(14px);
        }

        .status.error {
            color: var(--danger);
            border-color: #ffccc7;
            background: var(--danger-soft);
        }

        .status.show {
            display: flex;
        }

        .kpi-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(160px, 1fr));
            gap: 14px;
        }

        .kpi {
            min-height: 112px;
            padding: 18px;
            border-radius: var(--radius);
            border: 1px solid var(--line);
            background:
                linear-gradient(145deg, rgba(255, 255, 255, .11), rgba(255, 255, 255, .045)),
                var(--surface);
            box-shadow: var(--shadow-soft);
            display: grid;
            align-content: space-between;
            gap: 16px;
            position: relative;
            overflow: hidden;
            backdrop-filter: blur(18px);
            animation: cardIn .55s ease both;
        }

        .kpi::before {
            content: "";
            position: absolute;
            inset: 0;
            background: linear-gradient(90deg, rgba(31, 227, 187, .18), transparent 28%, rgba(255, 184, 77, .14));
            opacity: .85;
            pointer-events: none;
        }

        .kpi > * {
            position: relative;
        }

        .kpi span {
            color: var(--muted);
            font-size: 13px;
            font-weight: 750;
        }

        .kpi strong {
            display: block;
            font-size: 30px;
            line-height: 1;
            color: #ffffff;
        }

        .kpi small {
            color: var(--muted);
        }

        .workspace {
            display: grid;
            grid-template-columns: minmax(290px, 390px) minmax(0, 1fr);
            gap: 20px;
            align-items: start;
        }

        .panel {
            background: var(--surface);
            border: 1px solid var(--line);
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            overflow: hidden;
            backdrop-filter: blur(20px);
            animation: cardIn .7s ease both;
        }

        .panel-header {
            min-height: 66px;
            padding: 17px 18px;
            border-bottom: 1px solid var(--line);
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            background: linear-gradient(90deg, rgba(255, 255, 255, .08), rgba(255, 255, 255, .025));
        }

        .panel-header h3 {
            margin: 0;
            font-size: 18px;
        }

        .panel-header span {
            color: var(--muted);
            font-size: 13px;
            font-weight: 750;
        }

        .panel-body {
            padding: 18px;
        }

        .form {
            display: grid;
            gap: 14px;
        }

        .form-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            padding-top: 2px;
        }

        .data-panel {
            min-width: 0;
        }

        .toolbar {
            padding: 14px 18px;
            border-bottom: 1px solid var(--line);
            display: grid;
            grid-template-columns: minmax(220px, 1fr) auto;
            gap: 12px;
            align-items: center;
            background: rgba(255, 255, 255, .04);
        }

        .search {
            position: relative;
        }

        .search svg {
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--muted);
        }

        .search input {
            padding-left: 40px;
            background: #ffffff;
        }

        .table-wrap {
            overflow-x: auto;
        }

        table {
            width: 100%;
            min-width: 780px;
            border-collapse: collapse;
        }

        th,
        td {
            padding: 15px 18px;
            text-align: left;
            border-bottom: 1px solid var(--line);
            vertical-align: middle;
        }

        th {
            color: var(--muted);
            font-size: 12px;
            font-weight: 900;
            text-transform: uppercase;
            background: rgba(255, 255, 255, .04);
        }

        td {
            color: var(--ink-soft);
        }

        tr:hover td {
            background: rgba(255, 255, 255, .055);
        }

        tr:last-child td {
            border-bottom: 0;
        }

        .person {
            display: flex;
            gap: 12px;
            align-items: center;
            color: var(--ink);
            font-weight: 850;
        }

        .person-initials {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            display: grid;
            place-items: center;
            color: #061015;
            background: linear-gradient(135deg, var(--primary), var(--accent));
            font-size: 12px;
            font-weight: 900;
            box-shadow: 0 0 20px rgba(31, 227, 187, .16);
        }

        .email-pill {
            display: inline-flex;
            align-items: center;
            max-width: 260px;
            min-height: 30px;
            padding: 5px 10px;
            border-radius: 999px;
            color: #d9ecff;
            background: var(--info-soft);
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .row-actions {
            display: flex;
            gap: 8px;
            justify-content: flex-end;
        }

        .empty {
            padding: 42px 20px;
            display: grid;
            place-items: center;
            gap: 14px;
            color: var(--muted);
            text-align: center;
        }

        .empty-visual {
            width: 150px;
            height: 96px;
            border: 1px solid var(--line);
            border-radius: var(--radius);
            background:
                linear-gradient(90deg, rgba(31, 227, 187, .22) 0 24%, transparent 24%),
                linear-gradient(135deg, rgba(255, 255, 255, .14), rgba(255, 255, 255, .04));
            position: relative;
            overflow: hidden;
            box-shadow: var(--glow-primary);
        }

        .empty-visual::before,
        .empty-visual::after {
            content: "";
            position: absolute;
            left: 52px;
            right: 16px;
            height: 10px;
            border-radius: 999px;
            background: rgba(255, 255, 255, .22);
        }

        .empty-visual::before {
            top: 28px;
        }

        .empty-visual::after {
            top: 54px;
            width: 54px;
        }

        .drawer-backdrop {
            position: fixed;
            inset: 0;
            z-index: 30;
            display: none;
            background: rgba(3, 7, 12, .72);
            padding: 18px;
            align-items: center;
            justify-content: center;
            backdrop-filter: blur(10px);
        }

        .drawer-backdrop.show {
            display: flex;
        }

        .confirm-dialog {
            width: min(430px, 100%);
            background: var(--surface);
            border-radius: var(--radius);
            box-shadow: 0 28px 70px rgba(15, 23, 42, .24);
            border: 1px solid var(--line);
            padding: 20px;
            display: grid;
            gap: 16px;
            animation: popIn .2s ease both;
        }

        @keyframes atmosphere {
            from {
                transform: translateX(-2%) translateY(-1%);
                opacity: .52;
            }
            to {
                transform: translateX(2%) translateY(1%);
                opacity: .88;
            }
        }

        @keyframes enterUp {
            from {
                opacity: 0;
                transform: translateY(14px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        @keyframes cardIn {
            from {
                opacity: 0;
                transform: translateY(10px) scale(.985);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }

        @keyframes popIn {
            from {
                opacity: 0;
                transform: translateY(8px) scale(.97);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }

        .confirm-dialog h3 {
            margin: 0;
            font-size: 20px;
        }

        .confirm-dialog p {
            margin: 0;
            color: var(--muted);
            line-height: 1.5;
        }

        .confirm-actions {
            display: flex;
            justify-content: flex-end;
            flex-wrap: wrap;
            gap: 10px;
        }

        [hidden] {
            display: none !important;
        }

        @media (max-width: 1120px) {
            .app-shell {
                grid-template-columns: 1fr;
            }

            .sidebar {
                position: static;
                height: auto;
                grid-template-columns: 1fr;
            }

            .api-card {
                align-self: stretch;
            }

            .workspace {
                grid-template-columns: 1fr;
            }

            .kpi-grid {
                grid-template-columns: repeat(2, minmax(150px, 1fr));
            }
        }

        @media (max-width: 700px) {
            .main,
            .sidebar {
                padding: 18px;
            }

            .topbar,
            .toolbar {
                grid-template-columns: 1fr;
            }

            .top-actions,
            .toolbar .btn {
                justify-content: stretch;
            }

            .btn {
                width: 100%;
            }

            .icon-btn {
                width: 42px;
            }

            .kpi-grid {
                grid-template-columns: 1fr;
            }

            .row-actions .icon-btn {
                width: 38px;
            }
        }
    </style>
</head>
<body>
    <div class="app-shell">
        <aside class="sidebar">
            <div class="brand">
                <div class="brand-mark">PA</div>
                <div>
                    <h1>Personas API</h1>
                    <span>Laravel + Sanctum</span>
                </div>
            </div>

            <section class="auth-card" id="authPanel">
                <div class="tabs" aria-label="Autenticacion">
                    <button class="tab active" type="button" data-auth-tab="login">Login</button>
                    <button class="tab" type="button" data-auth-tab="register">Registro</button>
                </div>

                <form class="side-form" id="loginForm">
                    <label>
                        Email
                        <input id="loginEmail" type="email" autocomplete="email" placeholder="admin@mail.com" required>
                    </label>
                    <label>
                        Password
                        <input id="loginPassword" type="password" autocomplete="current-password" placeholder="Minimo 8 caracteres" required>
                    </label>
                    <button class="btn" type="submit">
                        <svg viewBox="0 0 24 24"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><path d="M10 17l5-5-5-5"/><path d="M15 12H3"/></svg>
                        Entrar
                    </button>
                </form>

                <form class="side-form" id="registerForm" hidden>
                    <label>
                        Nombre
                        <input id="registerName" type="text" autocomplete="name" placeholder="Tu nombre" required>
                    </label>
                    <label>
                        Email
                        <input id="registerEmail" type="email" autocomplete="email" placeholder="correo@mail.com" required>
                    </label>
                    <label>
                        Password
                        <input id="registerPassword" type="password" autocomplete="new-password" placeholder="Minimo 8 caracteres" minlength="8" required>
                    </label>
                    <button class="btn" type="submit">
                        <svg viewBox="0 0 24 24"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M19 8v6"/><path d="M22 11h-6"/></svg>
                        Crear cuenta
                    </button>
                </form>
            </section>

            <section class="session-card" id="sessionPanel" hidden>
                <div class="session-user">
                    <div class="avatar" id="sessionAvatar">U</div>
                    <div>
                        <strong id="sessionUser">Usuario</strong>
                        <span id="sessionEmail">Sesion activa</span>
                    </div>
                </div>
                <div class="token-preview" id="tokenPreview"></div>
                <button class="btn ghost" id="logoutButton" type="button">
                    <svg viewBox="0 0 24 24"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><path d="M16 17l5-5-5-5"/><path d="M21 12H9"/></svg>
                    Cerrar sesion
                </button>
            </section>

            <section class="api-card">
                <h2>Rutas conectadas</h2>
                <div class="endpoint-list">
                    <div class="endpoint"><span class="method">POST</span><span>/api/login</span></div>
                    <div class="endpoint"><span class="method">POST</span><span>/api/register</span></div>
                    <div class="endpoint"><span class="method">GET</span><span>/api/personas</span></div>
                    <div class="endpoint"><span class="method">POST</span><span>/api/personas</span></div>
                    <div class="endpoint"><span class="method">PUT</span><span>/api/personas/{id}</span></div>
                    <div class="endpoint"><span class="method">DEL</span><span>/api/personas/{id}</span></div>
                </div>
            </section>
        </aside>

        <main class="main">
            <header class="topbar">
                <div>
                    <p class="eyebrow">Panel operativo</p>
                    <h2>Gestion de personas</h2>
                    <p>Una interfaz directa para trabajar con autenticacion, tokens y operaciones CRUD sobre tu API REST.</p>
                </div>
                <div class="top-actions">
                    <button class="btn secondary" id="validateTokenButton" type="button">
                        <svg viewBox="0 0 24 24"><path d="M20 6L9 17l-5-5"/></svg>
                        Validar token
                    </button>
                    <button class="btn" id="refreshButton" type="button">
                        <svg viewBox="0 0 24 24"><path d="M21 12a9 9 0 0 1-15 6.7L3 16"/><path d="M3 21v-5h5"/><path d="M3 12a9 9 0 0 1 15-6.7L21 8"/><path d="M21 3v5h-5"/></svg>
                        Actualizar
                    </button>
                </div>
            </header>

            <div class="status" id="statusBox"></div>

            <section class="kpi-grid" aria-label="Resumen">
                <article class="kpi">
                    <span>Total personas</span>
                    <strong id="totalPersonas">0</strong>
                    <small>Registros cargados</small>
                </article>
                <article class="kpi">
                    <span>Correos unicos</span>
                    <strong id="uniqueEmails">0</strong>
                    <small>Validado por backend</small>
                </article>
                <article class="kpi">
                    <span>Dominios</span>
                    <strong id="domainCount">0</strong>
                    <small>Detectados en la lista</small>
                </article>
                <article class="kpi">
                    <span>Estado</span>
                    <strong id="authState">OFF</strong>
                    <small id="authStateText">Sin token activo</small>
                </article>
            </section>

            <section class="workspace">
                <article class="panel">
                    <div class="panel-header">
                        <div>
                            <h3 id="formTitle">Nueva persona</h3>
                            <span id="formSubtitle">Crear registro</span>
                        </div>
                    </div>
                    <div class="panel-body">
                        <form class="form" id="personaForm">
                            <input id="personaId" type="hidden">
                            <label>
                                Nombre
                                <input id="personaNombre" type="text" placeholder="Carlos" required>
                            </label>
                            <label>
                                Apellido
                                <input id="personaApellido" type="text" placeholder="Ramirez" required>
                            </label>
                            <label>
                                Email
                                <input id="personaEmail" type="email" placeholder="carlos@mail.com" required>
                            </label>
                            <div class="form-actions">
                                <button class="btn" type="submit">
                                    <svg viewBox="0 0 24 24"><path d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2z"/><path d="M17 21v-8H7v8"/><path d="M7 3v5h8"/></svg>
                                    Guardar
                                </button>
                                <button class="btn secondary" id="cancelEditButton" type="button" hidden>
                                    <svg viewBox="0 0 24 24"><path d="M18 6L6 18"/><path d="M6 6l12 12"/></svg>
                                    Cancelar
                                </button>
                            </div>
                        </form>
                    </div>
                </article>

                <article class="panel data-panel">
                    <div class="panel-header">
                        <div>
                            <h3>Directorio</h3>
                            <span id="counter">0 registros</span>
                        </div>
                    </div>
                    <div class="toolbar">
                        <div class="search">
                            <svg viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
                            <input id="searchInput" type="search" placeholder="Buscar por nombre, apellido o email">
                        </div>
                        <button class="btn warning" id="clearSearchButton" type="button">
                            <svg viewBox="0 0 24 24"><path d="M3 6h18"/><path d="M8 6V4h8v2"/><path d="M19 6l-1 14H6L5 6"/><path d="M10 11v5"/><path d="M14 11v5"/></svg>
                            Limpiar
                        </button>
                    </div>
                    <div class="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th>Persona</th>
                                    <th>Email</th>
                                    <th>ID</th>
                                    <th>Actualizado</th>
                                    <th style="text-align: right;">Acciones</th>
                                </tr>
                            </thead>
                            <tbody id="personasTable"></tbody>
                        </table>
                        <div class="empty" id="emptyState">
                            <div class="empty-visual"></div>
                            <span>Inicia sesion para cargar personas.</span>
                        </div>
                    </div>
                </article>
            </section>
        </main>
    </div>

    <div class="drawer-backdrop" id="confirmDialog" role="dialog" aria-modal="true" aria-labelledby="confirmTitle">
        <div class="confirm-dialog">
            <h3 id="confirmTitle">Eliminar persona</h3>
            <p id="confirmText">Esta accion no se puede deshacer.</p>
            <div class="confirm-actions">
                <button class="btn secondary" id="cancelDeleteButton" type="button">Cancelar</button>
                <button class="btn danger" id="confirmDeleteButton" type="button">Eliminar</button>
            </div>
        </div>
    </div>

    <script>
        const apiBase = '/api';
        const tokenKey = 'personas_api_token';
        const userKey = 'personas_api_user';
        const icons = {
            edit: '<svg viewBox="0 0 24 24"><path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4Z"/></svg>',
            trash: '<svg viewBox="0 0 24 24"><path d="M3 6h18"/><path d="M8 6V4h8v2"/><path d="M19 6l-1 14H6L5 6"/><path d="M10 11v5"/><path d="M14 11v5"/></svg>',
        };

        const state = {
            token: localStorage.getItem(tokenKey),
            user: JSON.parse(localStorage.getItem(userKey) || 'null'),
            personas: [],
            search: '',
            pendingDeleteId: null,
        };

        const elements = {
            authPanel: document.getElementById('authPanel'),
            sessionPanel: document.getElementById('sessionPanel'),
            sessionAvatar: document.getElementById('sessionAvatar'),
            sessionUser: document.getElementById('sessionUser'),
            sessionEmail: document.getElementById('sessionEmail'),
            tokenPreview: document.getElementById('tokenPreview'),
            statusBox: document.getElementById('statusBox'),
            loginForm: document.getElementById('loginForm'),
            registerForm: document.getElementById('registerForm'),
            personaForm: document.getElementById('personaForm'),
            personasTable: document.getElementById('personasTable'),
            emptyState: document.getElementById('emptyState'),
            counter: document.getElementById('counter'),
            formTitle: document.getElementById('formTitle'),
            formSubtitle: document.getElementById('formSubtitle'),
            personaId: document.getElementById('personaId'),
            personaNombre: document.getElementById('personaNombre'),
            personaApellido: document.getElementById('personaApellido'),
            personaEmail: document.getElementById('personaEmail'),
            cancelEditButton: document.getElementById('cancelEditButton'),
            refreshButton: document.getElementById('refreshButton'),
            validateTokenButton: document.getElementById('validateTokenButton'),
            logoutButton: document.getElementById('logoutButton'),
            searchInput: document.getElementById('searchInput'),
            clearSearchButton: document.getElementById('clearSearchButton'),
            totalPersonas: document.getElementById('totalPersonas'),
            uniqueEmails: document.getElementById('uniqueEmails'),
            domainCount: document.getElementById('domainCount'),
            authState: document.getElementById('authState'),
            authStateText: document.getElementById('authStateText'),
            confirmDialog: document.getElementById('confirmDialog'),
            confirmText: document.getElementById('confirmText'),
            cancelDeleteButton: document.getElementById('cancelDeleteButton'),
            confirmDeleteButton: document.getElementById('confirmDeleteButton'),
        };

        function headers(withAuth = false) {
            const baseHeaders = { Accept: 'application/json', 'Content-Type': 'application/json' };
            if (withAuth && state.token) {
                baseHeaders.Authorization = `Bearer ${state.token}`;
            }
            return baseHeaders;
        }

        async function request(path, options = {}) {
            const response = await fetch(`${apiBase}${path}`, options);
            const contentType = response.headers.get('content-type') || '';
            const data = contentType.includes('application/json') ? await response.json() : null;

            if (!response.ok) {
                const message = data?.message || parseValidationMessage(data) || 'No se pudo completar la accion.';
                throw new Error(message);
            }

            return data;
        }

        function parseValidationMessage(data) {
            const firstField = data?.errors ? Object.keys(data.errors)[0] : null;
            return firstField ? data.errors[firstField][0] : null;
        }

        function showStatus(message, isError = false) {
            elements.statusBox.innerHTML = `${isError ? iconAlert() : iconCheck()}<span>${escapeHtml(message)}</span>`;
            elements.statusBox.classList.toggle('error', isError);
            elements.statusBox.classList.add('show');
            window.clearTimeout(showStatus.timer);
            showStatus.timer = window.setTimeout(() => elements.statusBox.classList.remove('show'), 3800);
        }

        function iconCheck() {
            return '<svg viewBox="0 0 24 24"><path d="M20 6L9 17l-5-5"/></svg>';
        }

        function iconAlert() {
            return '<svg viewBox="0 0 24 24"><path d="M10.3 3.9L1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0Z"/><path d="M12 9v4"/><path d="M12 17h.01"/></svg>';
        }

        function saveSession(payload) {
            state.token = payload.token || state.token;
            state.user = payload.user || state.user;
            localStorage.setItem(tokenKey, state.token);
            localStorage.setItem(userKey, JSON.stringify(state.user));
            renderSession();
            renderStats();
        }

        function clearSession() {
            state.token = null;
            state.user = null;
            state.personas = [];
            state.search = '';
            localStorage.removeItem(tokenKey);
            localStorage.removeItem(userKey);
            elements.searchInput.value = '';
            renderSession();
            renderPersonas();
            renderStats();
            resetPersonaForm();
        }

        function renderSession() {
            const hasSession = Boolean(state.token);
            const displayName = state.user?.name || 'Usuario';
            elements.authPanel.hidden = hasSession;
            elements.sessionPanel.hidden = !hasSession;
            elements.sessionAvatar.textContent = initials(displayName);
            elements.sessionUser.textContent = displayName;
            elements.sessionEmail.textContent = state.user?.email || 'Sesion activa';
            elements.tokenPreview.textContent = state.token ? `Bearer ${state.token}` : '';
        }

        function renderStats() {
            const emails = state.personas.map((item) => item.email).filter(Boolean);
            const domains = emails.map((email) => email.split('@')[1]).filter(Boolean);
            elements.totalPersonas.textContent = state.personas.length;
            elements.uniqueEmails.textContent = new Set(emails).size;
            elements.domainCount.textContent = new Set(domains).size;
            elements.authState.textContent = state.token ? 'ON' : 'OFF';
            elements.authStateText.textContent = state.token ? 'Token activo' : 'Sin token activo';
        }

        function initials(value) {
            return String(value || 'U').trim().split(/\s+/).slice(0, 2).map((part) => part[0] || '').join('').toUpperCase();
        }

        function escapeHtml(value) {
            return String(value ?? '')
                .replaceAll('&', '&amp;')
                .replaceAll('<', '&lt;')
                .replaceAll('>', '&gt;')
                .replaceAll('"', '&quot;')
                .replaceAll("'", '&#039;');
        }

        function filteredPersonas() {
            const query = state.search.trim().toLowerCase();
            if (!query) {
                return state.personas;
            }

            return state.personas.filter((persona) => {
                const haystack = `${persona.nombre} ${persona.apellido} ${persona.email}`.toLowerCase();
                return haystack.includes(query);
            });
        }

        function renderPersonas() {
            const personas = filteredPersonas();
            elements.personasTable.innerHTML = '';
            elements.counter.textContent = `${personas.length} de ${state.personas.length} registros`;

            if (!state.token) {
                showEmpty('Inicia sesion para cargar personas.');
                return;
            }

            if (state.personas.length === 0) {
                showEmpty('Todavia no hay personas registradas.');
                return;
            }

            if (personas.length === 0) {
                showEmpty('No hay resultados con esa busqueda.');
                return;
            }

            elements.emptyState.hidden = true;

            personas.forEach((persona) => {
                const fullName = `${persona.nombre} ${persona.apellido}`.trim();
                const updatedAt = persona.updated_at ? new Date(persona.updated_at).toLocaleDateString() : 'Sin fecha';
                const row = document.createElement('tr');
                row.innerHTML = `
                    <td>
                        <div class="person">
                            <span class="person-initials">${escapeHtml(initials(fullName))}</span>
                            <span>${escapeHtml(fullName)}</span>
                        </div>
                    </td>
                    <td><span class="email-pill">${escapeHtml(persona.email)}</span></td>
                    <td>#${persona.id}</td>
                    <td>${escapeHtml(updatedAt)}</td>
                    <td>
                        <div class="row-actions">
                            <button class="icon-btn" type="button" title="Editar" aria-label="Editar" data-edit="${persona.id}">${icons.edit}</button>
                            <button class="icon-btn danger" type="button" title="Borrar" aria-label="Borrar" data-delete="${persona.id}">${icons.trash}</button>
                        </div>
                    </td>
                `;
                elements.personasTable.appendChild(row);
            });
        }

        function showEmpty(message) {
            elements.emptyState.hidden = false;
            elements.emptyState.querySelector('span').textContent = message;
        }

        async function loadPersonas(showMessage = false) {
            if (!state.token) {
                showStatus('Primero inicia sesion.', true);
                return;
            }

            state.personas = await request('/personas', { method: 'GET', headers: headers(true) });
            renderPersonas();
            renderStats();

            if (showMessage) {
                showStatus('Lista actualizada.');
            }
        }

        function resetPersonaForm() {
            elements.personaId.value = '';
            elements.personaNombre.value = '';
            elements.personaApellido.value = '';
            elements.personaEmail.value = '';
            elements.formTitle.textContent = 'Nueva persona';
            elements.formSubtitle.textContent = 'Crear registro';
            elements.cancelEditButton.hidden = true;
        }

        function editPersona(id) {
            const persona = state.personas.find((item) => Number(item.id) === Number(id));
            if (!persona) {
                return;
            }

            elements.personaId.value = persona.id;
            elements.personaNombre.value = persona.nombre;
            elements.personaApellido.value = persona.apellido;
            elements.personaEmail.value = persona.email;
            elements.formTitle.textContent = `Editar #${persona.id}`;
            elements.formSubtitle.textContent = 'Actualizar registro';
            elements.cancelEditButton.hidden = false;
            elements.personaNombre.focus();
        }

        function openDeleteDialog(id) {
            const persona = state.personas.find((item) => Number(item.id) === Number(id));
            state.pendingDeleteId = id;
            elements.confirmText.textContent = persona
                ? `Se eliminara a ${persona.nombre} ${persona.apellido}. Esta accion no se puede deshacer.`
                : 'Esta accion no se puede deshacer.';
            elements.confirmDialog.classList.add('show');
            elements.confirmDeleteButton.focus();
        }

        function closeDeleteDialog() {
            state.pendingDeleteId = null;
            elements.confirmDialog.classList.remove('show');
        }

        async function deletePersona() {
            if (!state.pendingDeleteId) {
                return;
            }

            await request(`/personas/${state.pendingDeleteId}`, { method: 'DELETE', headers: headers(true) });
            closeDeleteDialog();
            showStatus('Persona eliminada.');
            await loadPersonas();
        }

        document.querySelectorAll('[data-auth-tab]').forEach((button) => {
            button.addEventListener('click', () => {
                const mode = button.dataset.authTab;
                document.querySelectorAll('[data-auth-tab]').forEach((tab) => tab.classList.toggle('active', tab === button));
                elements.loginForm.hidden = mode !== 'login';
                elements.registerForm.hidden = mode !== 'register';
            });
        });

        elements.registerForm.addEventListener('submit', async (event) => {
            event.preventDefault();

            try {
                const payload = await request('/register', {
                    method: 'POST',
                    headers: headers(),
                    body: JSON.stringify({
                        name: document.getElementById('registerName').value,
                        email: document.getElementById('registerEmail').value,
                        password: document.getElementById('registerPassword').value,
                    }),
                });

                saveSession(payload);
                showStatus('Cuenta creada y sesion iniciada.');
                await loadPersonas();
            } catch (error) {
                showStatus(error.message, true);
            }
        });

        elements.loginForm.addEventListener('submit', async (event) => {
            event.preventDefault();

            try {
                const payload = await request('/login', {
                    method: 'POST',
                    headers: headers(),
                    body: JSON.stringify({
                        email: document.getElementById('loginEmail').value,
                        password: document.getElementById('loginPassword').value,
                    }),
                });

                saveSession(payload);
                showStatus('Sesion iniciada.');
                await loadPersonas();
            } catch (error) {
                showStatus(error.message, true);
            }
        });

        elements.personaForm.addEventListener('submit', async (event) => {
            event.preventDefault();

            if (!state.token) {
                showStatus('Primero inicia sesion.', true);
                return;
            }

            const id = elements.personaId.value;
            const isEditing = Boolean(id);

            try {
                await request(isEditing ? `/personas/${id}` : '/personas', {
                    method: isEditing ? 'PUT' : 'POST',
                    headers: headers(true),
                    body: JSON.stringify({
                        nombre: elements.personaNombre.value,
                        apellido: elements.personaApellido.value,
                        email: elements.personaEmail.value,
                    }),
                });

                showStatus(isEditing ? 'Persona actualizada.' : 'Persona creada.');
                resetPersonaForm();
                await loadPersonas();
            } catch (error) {
                showStatus(error.message, true);
            }
        });

        elements.personasTable.addEventListener('click', (event) => {
            const editButton = event.target.closest('[data-edit]');
            const deleteButton = event.target.closest('[data-delete]');

            if (editButton) {
                editPersona(editButton.dataset.edit);
            }

            if (deleteButton) {
                openDeleteDialog(deleteButton.dataset.delete);
            }
        });

        elements.searchInput.addEventListener('input', (event) => {
            state.search = event.target.value;
            renderPersonas();
        });

        elements.clearSearchButton.addEventListener('click', () => {
            state.search = '';
            elements.searchInput.value = '';
            renderPersonas();
        });

        elements.cancelEditButton.addEventListener('click', resetPersonaForm);
        elements.cancelDeleteButton.addEventListener('click', closeDeleteDialog);
        elements.confirmDeleteButton.addEventListener('click', async () => {
            try {
                await deletePersona();
            } catch (error) {
                showStatus(error.message, true);
            }
        });

        elements.confirmDialog.addEventListener('click', (event) => {
            if (event.target === elements.confirmDialog) {
                closeDeleteDialog();
            }
        });

        elements.refreshButton.addEventListener('click', async () => {
            try {
                await loadPersonas(true);
            } catch (error) {
                showStatus(error.message, true);
            }
        });

        elements.validateTokenButton.addEventListener('click', async () => {
            if (!state.token) {
                showStatus('No hay token guardado.', true);
                return;
            }

            try {
                const payload = await request('/login', { method: 'POST', headers: headers(true) });
                saveSession(payload);
                showStatus('Token validado.');
            } catch (error) {
                clearSession();
                showStatus('Token invalido. Inicia sesion otra vez.', true);
            }
        });

        elements.logoutButton.addEventListener('click', async () => {
            try {
                await request('/logout', { method: 'POST', headers: headers(true) });
            } catch (error) {
                showStatus(error.message, true);
            } finally {
                clearSession();
                showStatus('Sesion cerrada.');
            }
        });

        renderSession();
        renderPersonas();
        renderStats();

        if (state.token) {
            loadPersonas().catch(() => {
                clearSession();
                showStatus('Tu token ya no es valido. Inicia sesion otra vez.', true);
            });
        }
    </script>
</body>
</html>
