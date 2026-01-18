<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <meta name="description" content="Real-time server metrics dashboard for EC2 instance monitoring">
            <meta http-equiv="refresh" content="5">
            <title>CloudMetrics | ${hostname}</title>
            <style>
                /* ========================================
           Design Tokens - Premium Cloud Theme
           ======================================== */
                :root {
                    /* Modern System Font Stack */
                    --font-sans: -apple-system, BlinkMacSystemFont, "Inter", "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif, "Apple Color Emoji", "Segoe UI Emoji";
                    --font-mono: "JetBrains Mono", ui-monospace, SFMono-Regular, "SF Mono", Menlo, Consolas, "Liberation Mono", monospace;

                    /* Palette - Deep Space Dark */
                    --color-bg-base: #0d1117;
                    --color-bg-surface: #161b22;
                    --color-bg-elevated: #21262d;
                    --color-bg-overlay: #30363d;

                    /* Functional Colors */
                    --color-text-primary: #f0f6fc;
                    --color-text-secondary: #8b949e;
                    --color-text-tertiary: #6e7681;
                    --color-accent: #58a6ff;

                    /* Metric Colors (Neon/Vibrant) */
                    --color-cpu: #58a6ff;
                    /* Blue */
                    --color-memory: #a371f7;
                    /* Purple */
                    --color-disk: #3fb950;
                    /* Green */
                    --color-uptime: #e3b341;
                    /* Gold */

                    /* State Colors */
                    --color-success: #3fb950;
                    --color-warning: #d29922;
                    --color-danger: #f85149;
                    --color-info: #58a6ff;

                    /* Borders */
                    --color-border-default: #30363d;
                    --color-border-subtle: rgba(240, 246, 252, 0.1);
                    --color-border-active: #8b949e;

                    /* Spacing */
                    --space-1: 0.25rem;
                    --space-2: 0.5rem;
                    --space-3: 0.75rem;
                    --space-4: 1rem;
                    --space-5: 1.25rem;
                    --space-6: 1.5rem;
                    --space-8: 2rem;

                    /* Radius */
                    --radius-sm: 4px;
                    --radius-md: 6px;
                    --radius-lg: 12px;
                    --radius-full: 9999px;

                    /* Typography */
                    --text-xs: 0.75rem;
                    --text-sm: 0.875rem;
                    --text-base: 1rem;
                    --text-lg: 1.125rem;
                    --text-xl: 1.25rem;
                    --text-2xl: 1.5rem;
                    --text-3xl: 2.25rem;
                    --text-4xl: 3rem;

                    /* Effects */
                    --shadow-card: 0 1px 3px rgba(0, 0, 0, 0.3), 0 1px 2px rgba(0, 0, 0, 0.5);
                    --shadow-card-hover: 0 12px 32px rgba(0, 0, 0, 0.4), 0 4px 12px rgba(0, 0, 0, 0.3);
                    --shadow-glow: 0 0 20px rgba(88, 166, 255, 0.15);
                    --transition-base: 250ms cubic-bezier(0.4, 0, 0.2, 1);
                }

                /* Reset & Base */
                *,
                *::before,
                *::after {
                    box-sizing: border-box;
                    margin: 0;
                    padding: 0;
                }

                html {
                    font-size: 16px;
                    -webkit-font-smoothing: antialiased;
                    -moz-osx-font-smoothing: grayscale;
                }

                body {
                    font-family: var(--font-sans);
                    background-color: var(--color-bg-base);
                    color: var(--color-text-primary);
                    line-height: 1.5;
                    min-height: 100vh;
                    /* Subtle top gradient for depth */
                    background-image:
                        radial-gradient(circle at 50% 0%, #1c2333 0%, transparent 45%),
                        radial-gradient(circle at 100% 0%, rgba(88, 166, 255, 0.05) 0%, transparent 20%);
                    background-attachment: fixed;
                }

                /* Layout */
                .app {
                    max-width: 1280px;
                    margin: 0 auto;
                    padding: var(--space-6);
                }

                @media (min-width: 768px) {
                    .app {
                        padding: var(--space-8);
                    }
                }

                /* Header */
                .header {
                    margin-bottom: var(--space-8);
                    padding-bottom: var(--space-6);
                    border-bottom: 1px solid var(--color-border-default);
                }

                .header__top {
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                    flex-wrap: wrap;
                    gap: var(--space-4);
                    margin-bottom: var(--space-4);
                }

                .header__brand {
                    display: flex;
                    align-items: center;
                    gap: var(--space-3);
                }

                .header__logo {
                    font-size: 2rem;
                    /* Glowing logo effect */
                    background: linear-gradient(135deg, var(--color-cpu), var(--color-memory));
                    -webkit-background-clip: text;
                    background-clip: text;
                    -webkit-text-fill-color: transparent;
                    filter: drop-shadow(0 2px 8px rgba(88, 166, 255, 0.3));
                }

                .header__title {
                    font-size: var(--text-2xl);
                    font-weight: 700;
                    letter-spacing: -0.03em;
                    color: var(--color-text-primary);
                }

                .header__status {
                    display: inline-flex;
                    align-items: center;
                    gap: 0.5rem;
                    padding: 0.35rem 1rem;
                    background: rgba(63, 185, 80, 0.1);
                    border: 1px solid rgba(63, 185, 80, 0.25);
                    border-radius: var(--radius-full);
                    color: var(--color-success);
                    font-size: var(--text-sm);
                    font-weight: 600;
                    text-transform: uppercase;
                    letter-spacing: 0.05em;
                    box-shadow: 0 0 12px rgba(63, 185, 80, 0.15);
                }

                .header__status::before {
                    content: '';
                    width: 8px;
                    height: 8px;
                    background: currentColor;
                    border-radius: 50%;
                    box-shadow: 0 0 8px currentColor;
                    animation: pulse 2s infinite;
                }

                @keyframes pulse {
                    0% {
                        opacity: 0.5;
                        transform: scale(0.9);
                    }

                    50% {
                        opacity: 1;
                        transform: scale(1.1);
                    }

                    100% {
                        opacity: 0.5;
                        transform: scale(0.9);
                    }
                }

                .header__meta {
                    display: flex;
                    gap: 2rem;
                    font-size: var(--text-sm);
                    color: var(--color-text-secondary);
                    flex-wrap: wrap;
                }

                .header__meta-item {
                    display: flex;
                    align-items: center;
                    gap: 0.5rem;
                }

                .header__meta-label {
                    color: var(--color-text-tertiary);
                }

                .header__meta-value {
                    color: var(--color-text-primary);
                    font-weight: 500;
                    font-family: var(--font-mono);
                    background: var(--color-bg-surface);
                    padding: 2px 6px;
                    border-radius: 4px;
                    border: 1px solid var(--color-border-default);
                }

                /* Metrics Grid */
                .metrics {
                    display: grid;
                    grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
                    gap: var(--space-5);
                    margin-bottom: var(--space-8);
                }

                /* Card Component */
                .card {
                    position: relative;
                    background: var(--color-bg-surface);
                    border: 1px solid var(--color-border-default);
                    border-radius: var(--radius-lg);
                    padding: var(--space-5);
                    transition: transform var(--transition-base), box-shadow var(--transition-base), border-color var(--transition-base);
                    box-shadow: var(--shadow-card);
                    overflow: hidden;
                    display: flex;
                    flex-direction: column;
                }

                /* Top colored glowing line */
                .card::before {
                    content: '';
                    position: absolute;
                    top: 0;
                    left: 0;
                    right: 0;
                    height: 2px;
                    background: var(--card-color, var(--color-info));
                    opacity: 0.8;
                    box-shadow: 0 0 10px var(--card-color, var(--color-info));
                    transition: height 0.2s ease;
                }

                .card:hover {
                    transform: translateY(-5px);
                    border-color: var(--card-color, var(--color-info));
                    box-shadow: var(--shadow-card-hover), 0 0 0 1px var(--card-color, var(--color-info));
                }

                .card:hover::before {
                    height: 3px;
                }

                /* Card Variants */
                .card--cpu {
                    --card-color: var(--color-cpu);
                }

                .card--memory {
                    --card-color: var(--color-memory);
                }

                .card--disk {
                    --card-color: var(--color-disk);
                }

                .card--uptime {
                    --card-color: var(--color-uptime);
                }

                .card__header {
                    display: flex;
                    justify-content: space-between;
                    margin-bottom: var(--space-4);
                }

                .card__icon {
                    width: 42px;
                    height: 42px;
                    border-radius: var(--radius-md);
                    background: var(--color-bg-elevated);
                    border: 1px solid var(--color-border-default);
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    font-size: 1.25rem;
                    transition: all var(--transition-base);
                }

                .card:hover .card__icon {
                    background: var(--color-bg-overlay);
                    color: var(--card-color);
                    border-color: var(--card-color);
                }

                .card__label {
                    display: block;
                    text-align: right;
                    font-size: 0.75rem;
                    font-weight: 700;
                    color: var(--color-text-tertiary);
                    text-transform: uppercase;
                    letter-spacing: 0.1em;
                    margin-bottom: 0.25rem;
                }

                .card__status {
                    display: inline-block;
                    font-size: 0.7rem;
                    font-weight: 700;
                    text-transform: uppercase;
                    letter-spacing: 0.05em;
                    padding: 2px 8px;
                    border-radius: 12px;
                    float: right;
                }

                .card__status--ok {
                    color: var(--color-success);
                    background: rgba(63, 185, 80, 0.1);
                }

                .card__status--warning {
                    color: var(--color-warning);
                    background: rgba(210, 153, 34, 0.1);
                }

                .card__status--critical {
                    color: var(--color-danger);
                    background: rgba(248, 81, 73, 0.1);
                }

                .card__value {
                    font-size: var(--text-3xl);
                    /* Increased size */
                    font-weight: 700;
                    color: var(--color-text-primary);
                    letter-spacing: -0.04em;
                    font-variant-numeric: tabular-nums;
                    margin-bottom: 0.25rem;
                    margin-top: auto;
                }

                .card__value-unit {
                    font-size: var(--text-lg);
                    font-weight: 400;
                    color: var(--color-text-tertiary);
                    margin-left: 2px;
                }

                .card__subtitle {
                    font-size: var(--text-sm);
                    color: var(--color-text-secondary);
                    margin-bottom: var(--space-4);
                }

                /* Progress Bar */
                .progress {
                    margin-top: var(--space-3);
                }

                .progress__bar {
                    height: 8px;
                    background: var(--color-bg-elevated);
                    border-radius: var(--radius-full);
                    overflow: hidden;
                    border: 1px solid rgba(0, 0, 0, 0.2);
                    position: relative;
                }

                .progress__fill {
                    height: 100%;
                    background: var(--card-color, var(--color-info));
                    border-radius: var(--radius-full);
                    transition: width 0.6s cubic-bezier(0.4, 0, 0.2, 1);
                    /* Glow effect on the bar */
                    box-shadow: 0 0 12px var(--card-color, var(--color-info));
                    position: relative;
                    z-index: 1;
                }

                /* Warning/Critical Progress overrides */
                .progress--warning .progress__fill {
                    background: var(--color-warning);
                    box-shadow: 0 0 12px var(--color-warning);
                }

                .progress--critical .progress__fill {
                    background: var(--color-danger);
                    box-shadow: 0 0 12px var(--color-danger);
                }

                .progress__labels {
                    display: flex;
                    justify-content: space-between;
                    font-size: 0.75rem;
                    color: var(--color-text-tertiary);
                    margin-top: 0.5rem;
                    font-family: var(--font-mono);
                }

                /* Info Grid - "Specs Sheet" Style */
                .info-grid {
                    display: grid;
                    grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
                    gap: 1px;
                    background: var(--color-border-default);
                    /* Grid lines */
                    border: 1px solid var(--color-border-default);
                    border-radius: var(--radius-lg);
                    overflow: hidden;
                }

                .info-item {
                    background: var(--color-bg-surface);
                    padding: var(--space-4);
                    display: flex;
                    flex-direction: column;
                    gap: 0.5rem;
                    transition: background 0.2s;
                }

                .info-item:hover {
                    background: var(--color-bg-elevated);
                }

                .info-item__label {
                    font-size: 0.7rem;
                    font-weight: 600;
                    text-transform: uppercase;
                    letter-spacing: 0.08em;
                    color: var(--color-text-tertiary);
                }

                .info-item__value {
                    font-size: 0.95rem;
                    font-weight: 500;
                    color: var(--color-text-primary);
                    font-family: var(--font-mono);
                    word-break: break-all;
                }

                .info-item__value--highlight {
                    color: var(--color-accent);
                }

                /* Footer */
                .footer {
                    margin-top: 4rem;
                    border-top: 1px solid var(--color-border-default);
                    padding-top: 2rem;
                    display: flex;
                    flex-wrap: wrap;
                    justify-content: space-between;
                    align-items: center;
                    gap: var(--space-4);
                    font-size: var(--text-sm);
                    color: var(--color-text-tertiary);
                }

                .footer__refresh {
                    display: inline-flex;
                    align-items: center;
                    gap: 0.5rem;
                    height: 36px;
                    padding: 0 1rem;
                    background: var(--color-bg-surface);
                    border: 1px solid var(--color-border-default);
                    border-radius: var(--radius-md);
                    color: var(--color-text-primary);
                    font-weight: 500;
                    text-decoration: none;
                    transition: all 0.2s ease;
                }

                .footer__refresh:hover {
                    border-color: var(--color-accent);
                    color: var(--color-accent);
                    background: rgba(88, 166, 255, 0.05);
                    box-shadow: 0 0 10px rgba(88, 166, 255, 0.1);
                }

                .footer__refresh-icon {
                    font-size: 1.1em;
                    transition: transform 0.5s ease;
                }

                .footer__refresh:hover .footer__refresh-icon {
                    transform: rotate(180deg);
                }

                /* Utility Helpers */
                .mono {
                    font-family: var(--font-mono);
                }

                .text-success {
                    color: var(--color-success);
                }

                .text-warning {
                    color: var(--color-warning);
                }

                .text-danger {
                    color: var(--color-danger);
                }

                .text-info {
                    color: var(--color-info);
                }

                /* Responsive */
                @media (max-width: 640px) {

                    .header__top,
                    .header__meta,
                    .footer {
                        flex-direction: column;
                        align-items: flex-start;
                    }

                    .metrics {
                        grid-template-columns: 1fr;
                    }

                    .card__value {
                        font-size: 2.5rem;
                    }

                    .info-grid {
                        grid-template-columns: 1fr 1fr;
                    }
                }
            </style>
        </head>

        <body>
            <div class="app">
                <!-- Header -->
                <header class="header">
                    <div class="header__top">
                        <div class="header__brand">
                            <div class="header__logo">☁</div>
                            <h1 class="header__title">CloudMetrics</h1>
                        </div>
                        <div class="header__status">
                            Healthy
                        </div>
                    </div>
                    <div class="header__meta">
                        <div class="header__meta-item">
                            <span class="header__meta-label">Host:</span>
                            <span class="header__meta-value">${hostname}</span>
                        </div>
                        <div class="header__meta-item">
                            <span class="header__meta-label">OS:</span>
                            <span class="header__meta-value">${osName}</span>
                        </div>
                        <div class="header__meta-item">
                            <span class="header__meta-label">Uptime:</span>
                            <span class="header__meta-value">${uptime}</span>
                        </div>
                    </div>
                </header>

                <!-- Metrics Cards -->
                <div class="metrics">
                    <!-- CPU Card -->
                    <div class="card card--cpu">
                        <div class="card__indicator"></div>
                        <div class="card__header">
                            <div>
                                <div class="card__icon">⚡</div>
                            </div>
                            <div>
                                <span class="card__label">CPU</span>
                                <c:choose>
                                    <c:when test="${cpuUsageRaw < 70}">
                                        <div class="card__status card__status--ok">OK</div>
                                    </c:when>
                                    <c:when test="${cpuUsageRaw < 90}">
                                        <div class="card__status card__status--warning">Warning</div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="card__status card__status--critical">Critical</div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                        <div class="card__value">
                            ${cpuUsage}<span class="card__value-unit">%</span>
                        </div>
                        <div class="card__subtitle">Processor utilization</div>
                        <div
                            class="progress <c:if test='${cpuUsageRaw >= 70 && cpuUsageRaw < 90}'>progress--warning</c:if><c:if test='${cpuUsageRaw >= 90}'>progress--critical</c:if>">
                            <div class="progress__bar">
                                <div class="progress__fill" style="width: ${cpuUsage}%"></div>
                            </div>
                            <div class="progress__labels">
                                <span>0%</span>
                                <span>100%</span>
                            </div>
                        </div>
                    </div>

                    <!-- Memory Card -->
                    <div class="card card--memory">
                        <div class="card__indicator"></div>
                        <div class="card__header">
                            <div>
                                <div class="card__icon">🧠</div>
                            </div>
                            <div>
                                <span class="card__label">Memory</span>
                                <c:choose>
                                    <c:when test="${memoryUsagePercentRaw < 75}">
                                        <div class="card__status card__status--ok">OK</div>
                                    </c:when>
                                    <c:when test="${memoryUsagePercentRaw < 90}">
                                        <div class="card__status card__status--warning">Warning</div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="card__status card__status--critical">Critical</div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                        <div class="card__value">${usedMemory}</div>
                        <div class="card__subtitle">of ${totalMemory} total</div>
                        <div
                            class="progress <c:if test='${memoryUsagePercentRaw >= 75 && memoryUsagePercentRaw < 90}'>progress--warning</c:if><c:if test='${memoryUsagePercentRaw >= 90}'>progress--critical</c:if>">
                            <div class="progress__bar">
                                <div class="progress__fill" style="width: ${memoryUsagePercent}%"></div>
                            </div>
                            <div class="progress__labels">
                                <span>${usedMemory}</span>
                                <span>${freeMemory} free</span>
                            </div>
                        </div>
                    </div>

                    <!-- Disk Card -->
                    <div class="card card--disk">
                        <div class="card__indicator"></div>
                        <div class="card__header">
                            <div>
                                <div class="card__icon">💾</div>
                            </div>
                            <div>
                                <span class="card__label">Disk</span>
                                <c:choose>
                                    <c:when test="${diskUsagePercentRaw < 80}">
                                        <div class="card__status card__status--ok">OK</div>
                                    </c:when>
                                    <c:when test="${diskUsagePercentRaw < 95}">
                                        <div class="card__status card__status--warning">Warning</div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="card__status card__status--critical">Critical</div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                        <div class="card__value">${diskUsed}</div>
                        <div class="card__subtitle">of ${diskTotal} total</div>
                        <div
                            class="progress <c:if test='${diskUsagePercentRaw >= 80 && diskUsagePercentRaw < 95}'>progress--warning</c:if><c:if test='${diskUsagePercentRaw >= 95}'>progress--critical</c:if>">
                            <div class="progress__bar">
                                <div class="progress__fill" style="width: ${diskUsagePercent}%"></div>
                            </div>
                            <div class="progress__labels">
                                <span>${diskUsed}</span>
                                <span>${diskFree} free</span>
                            </div>
                        </div>
                    </div>

                    <!-- Uptime Card -->
                    <div class="card card--uptime">
                        <div class="card__indicator"></div>
                        <div class="card__header">
                            <div>
                                <div class="card__icon">⏱️</div>
                            </div>
                            <div>
                                <span class="card__label">Uptime</span>
                                <div class="card__status card__status--ok">Online</div>
                            </div>
                        </div>
                        <div class="card__value" style="font-size: var(--text-xl);">${uptime}</div>
                        <div class="card__subtitle">Since last reboot</div>
                    </div>
                </div>

                <!-- System Information Grid -->
                <div class="info-grid">
                    <div class="info-item">
                        <div class="info-item__label">Hostname</div>
                        <div class="info-item__value info-item__value--highlight">${hostname}</div>
                    </div>
                    <div class="info-item">
                        <div class="info-item__label">Operating System</div>
                        <div class="info-item__value">${osName}</div>
                    </div>
                    <div class="info-item">
                        <div class="info-item__label">Kernel Version</div>
                        <div class="info-item__value">${osVersion}</div>
                    </div>
                    <div class="info-item">
                        <div class="info-item__label">Architecture</div>
                        <div class="info-item__value">${osArch}</div>
                    </div>
                    <div class="info-item">
                        <div class="info-item__label">CPU Cores</div>
                        <div class="info-item__value info-item__value--highlight">${availableProcessors}</div>
                    </div>
                    <div class="info-item">
                        <div class="info-item__label">Memory Usage</div>
                        <div class="info-item__value">${memoryUsagePercent}%</div>
                    </div>
                </div>

                <!-- Footer -->
                <footer class="footer">
                    <div class="footer__info">
                        Auto-refresh every 5 seconds • Server-side metrics collection
                    </div>
                    <a href="${pageContext.request.contextPath}/dashboard" class="footer__refresh">
                        <span class="footer__refresh-icon">↻</span>
                        Refresh Now
                    </a>
                </footer>
            </div>
        </body>

        </html>