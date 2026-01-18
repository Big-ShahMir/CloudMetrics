package com.nextwork.app.servlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.lang.management.ManagementFactory;
import java.lang.management.OperatingSystemMXBean;
import java.lang.management.RuntimeMXBean;
import java.net.InetAddress;
import java.net.UnknownHostException;

/**
 * Servlet that retrieves server system metrics using standard Java APIs.
 * Compatible with Servlet API 4.0+ and designed for Linux (AWS EC2).
 * 
 * Fixes applied:
 * - Division by zero protection for percentage calculations
 * - Removed Thread.sleep() to avoid blocking request threads
 * - Array bounds checking for /proc file parsing
 * - Null-safe System.getProperty() calls
 * - Caches OperatingSystemMXBean in init() for better performance
 */
@WebServlet(name = "SystemMetricsServlet", urlPatterns = {"/metrics"})
public class SystemMetricsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    
    // Cached MXBean instance - initialized once in init()
    private transient com.sun.management.OperatingSystemMXBean sunOsMxBean;
    private transient OperatingSystemMXBean osMxBean;

    @Override
    public void init() throws ServletException {
        super.init();
        // Cache the MXBean reference for better performance
        osMxBean = ManagementFactory.getOperatingSystemMXBean();
        if (osMxBean instanceof com.sun.management.OperatingSystemMXBean) {
            sunOsMxBean = (com.sun.management.OperatingSystemMXBean) osMxBean;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. CPU Usage - uses JMX (no blocking), falls back to /proc/stat
        double cpuUsage = getCpuUsage();
        request.setAttribute("cpuUsage", String.format("%.2f", cpuUsage));
        request.setAttribute("cpuUsageRaw", cpuUsage);  // Raw value for JSP comparisons

        // 2. Memory Metrics (using com.sun.management extension)
        long totalMemory = getTotalPhysicalMemory();
        long freeMemory = getFreePhysicalMemory();
        long usedMemory = totalMemory - freeMemory;

        // FIX: Division by zero protection
        double memoryUsagePercent = totalMemory > 0 
            ? (double) usedMemory / totalMemory * 100 
            : 0.0;

        request.setAttribute("totalMemory", formatBytes(totalMemory));
        request.setAttribute("usedMemory", formatBytes(usedMemory));
        request.setAttribute("freeMemory", formatBytes(freeMemory));
        request.setAttribute("memoryUsagePercent", String.format("%.2f", memoryUsagePercent));
        request.setAttribute("memoryUsagePercentRaw", memoryUsagePercent);  // Raw value for JSP

        // 3. Disk Metrics (root filesystem)
        File rootFs = new File("/");
        long diskTotal = rootFs.getTotalSpace();
        long diskFree = rootFs.getFreeSpace();
        long diskUsed = diskTotal - diskFree;

        // FIX: Division by zero protection
        double diskUsagePercent = diskTotal > 0 
            ? (double) diskUsed / diskTotal * 100 
            : 0.0;

        request.setAttribute("diskTotal", formatBytes(diskTotal));
        request.setAttribute("diskFree", formatBytes(diskFree));
        request.setAttribute("diskUsed", formatBytes(diskUsed));
        request.setAttribute("diskUsagePercent", String.format("%.2f", diskUsagePercent));
        request.setAttribute("diskUsagePercentRaw", diskUsagePercent);  // Raw value for JSP

        // 4. System Uptime (Linux-specific: read from /proc/uptime)
        long uptimeSeconds = getSystemUptime();
        request.setAttribute("uptime", formatUptime(uptimeSeconds));
        request.setAttribute("uptimeSeconds", uptimeSeconds);

        // 5. Hostname
        String hostname = getHostname();
        request.setAttribute("hostname", hostname);

        // 6. Operating System Name - FIX: Null-safe with defaults
        String osName = System.getProperty("os.name", "Unknown");
        String osVersion = System.getProperty("os.version", "");
        String osArch = System.getProperty("os.arch", "");
        request.setAttribute("osName", osName);
        request.setAttribute("osVersion", osVersion);
        request.setAttribute("osArch", osArch);
        request.setAttribute("osFullName", osName + " " + osVersion + " (" + osArch + ")");

        // Additional useful metrics
        int availableProcessors = Runtime.getRuntime().availableProcessors();
        request.setAttribute("availableProcessors", availableProcessors);

        // Forward to JSP view
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }

    /**
     * Retrieves CPU usage using JMX API (non-blocking).
     * Falls back to /proc/stat single-sample reading if JMX unavailable.
     * 
     * NOTE: Removed Thread.sleep() to avoid blocking Tomcat worker threads.
     * The JMX getSystemCpuLoad() returns a cached value that's updated by the JVM.
     * 
     * @return CPU usage percentage (0-100), or -1 if unavailable
     */
    private double getCpuUsage() {
        // Primary: Use JMX API (non-blocking, returns cached CPU load)
        if (sunOsMxBean != null) {
            double cpuLoad = sunOsMxBean.getSystemCpuLoad();
            if (cpuLoad >= 0) {
                return cpuLoad * 100.0;
            }
        }

        // Fallback: System load average (normalized to percentage)
        if (osMxBean != null) {
            double loadAvg = osMxBean.getSystemLoadAverage();
            if (loadAvg >= 0) {
                int processors = Runtime.getRuntime().availableProcessors();
                return Math.min(100.0, (loadAvg / processors) * 100.0);
            }
        }

        // Last resort: Read from /proc/stat (single sample, less accurate but non-blocking)
        return readCpuFromProcStatInstant();
    }

    /**
     * Reads instantaneous CPU statistics from /proc/stat.
     * This is a single-sample read and less accurate than delta-based calculation,
     * but it doesn't block the request thread.
     * 
     * @return Estimated CPU usage percentage, or -1 if unavailable
     */
    private double readCpuFromProcStatInstant() {
        File procStat = new File("/proc/stat");
        if (!procStat.exists()) {
            return -1.0;
        }

        try (BufferedReader reader = new BufferedReader(new FileReader(procStat))) {
            String line = reader.readLine();
            if (line == null || !line.startsWith("cpu ")) {
                return -1.0;
            }

            String[] parts = line.substring(4).trim().split("\\s+");
            // FIX: Array bounds check
            if (parts.length < 4) {
                return -1.0;
            }

            long user = Long.parseLong(parts[0]);
            long nice = Long.parseLong(parts[1]);
            long system = Long.parseLong(parts[2]);
            long idle = Long.parseLong(parts[3]);

            long total = user + nice + system + idle;
            if (total == 0) {
                return 0.0;
            }

            // Approximate: non-idle time as percentage of total
            return ((double) (total - idle) / total) * 100.0;

        } catch (IOException | NumberFormatException | ArrayIndexOutOfBoundsException e) {
            return -1.0;
        }
    }

    /**
     * Gets total physical memory using com.sun.management extension.
     */
    private long getTotalPhysicalMemory() {
        if (sunOsMxBean != null) {
            return sunOsMxBean.getTotalPhysicalMemorySize();
        }
        // Fallback: try reading from /proc/meminfo
        return getMemInfoValue("MemTotal");
    }

    /**
     * Gets free physical memory using com.sun.management extension.
     */
    private long getFreePhysicalMemory() {
        if (sunOsMxBean != null) {
            return sunOsMxBean.getFreePhysicalMemorySize();
        }
        // Fallback: try reading from /proc/meminfo
        return getMemInfoValue("MemAvailable");
    }

    /**
     * Reads a specific value from /proc/meminfo (Linux-specific).
     * Values in /proc/meminfo are in kB.
     */
    private long getMemInfoValue(String key) {
        File memInfo = new File("/proc/meminfo");
        if (!memInfo.exists()) {
            return 0;
        }

        try (BufferedReader reader = new BufferedReader(new FileReader(memInfo))) {
            String line;
            while ((line = reader.readLine()) != null) {
                if (line.startsWith(key + ":")) {
                    String[] parts = line.split("\\s+");
                    // FIX: Array bounds check
                    if (parts.length >= 2) {
                        return Long.parseLong(parts[1]) * 1024; // Convert kB to bytes
                    }
                }
            }
        } catch (IOException | NumberFormatException e) {
            // Ignore and return 0
        }
        return 0;
    }

    /**
     * Gets system uptime by reading /proc/uptime (Linux-specific).
     * /proc/uptime format: [uptime_seconds] [idle_seconds]
     */
    private long getSystemUptime() {
        File uptimeFile = new File("/proc/uptime");
        if (!uptimeFile.exists()) {
            // Fallback: use JVM uptime
            RuntimeMXBean runtimeMxBean = ManagementFactory.getRuntimeMXBean();
            return runtimeMxBean.getUptime() / 1000;
        }

        try (BufferedReader reader = new BufferedReader(new FileReader(uptimeFile))) {
            String line = reader.readLine();
            if (line != null) {
                String[] parts = line.split("\\s+");
                // FIX: Array bounds check before accessing parts[0]
                if (parts.length > 0 && !parts[0].isEmpty()) {
                    return (long) Double.parseDouble(parts[0]);
                }
            }
        } catch (IOException | NumberFormatException e) {
            // Fallback: use JVM uptime
            RuntimeMXBean runtimeMxBean = ManagementFactory.getRuntimeMXBean();
            return runtimeMxBean.getUptime() / 1000;
        }

        return 0;
    }

    /**
     * Gets the hostname of the server.
     */
    private String getHostname() {
        try {
            return InetAddress.getLocalHost().getHostName();
        } catch (UnknownHostException e) {
            // Fallback: try environment variable
            String hostname = System.getenv("HOSTNAME");
            if (hostname != null && !hostname.isEmpty()) {
                return hostname;
            }
            // Last resort: try reading /etc/hostname
            File hostnameFile = new File("/etc/hostname");
            if (hostnameFile.exists()) {
                try (BufferedReader reader = new BufferedReader(new FileReader(hostnameFile))) {
                    String line = reader.readLine();
                    if (line != null) {
                        return line.trim();
                    }
                } catch (IOException ex) {
                    // Ignore
                }
            }
            return "unknown";
        }
    }

    /**
     * Formats bytes into a human-readable string (KB, MB, GB, TB).
     */
    private String formatBytes(long bytes) {
        if (bytes < 0) {
            return "N/A";
        }

        final String[] units = {"B", "KB", "MB", "GB", "TB"};
        int unitIndex = 0;
        double value = bytes;

        while (value >= 1024 && unitIndex < units.length - 1) {
            value /= 1024;
            unitIndex++;
        }

        return String.format("%.2f %s", value, units[unitIndex]);
    }

    /**
     * Formats uptime seconds into a human-readable string.
     */
    private String formatUptime(long totalSeconds) {
        if (totalSeconds < 0) {
            return "N/A";
        }

        long days = totalSeconds / 86400;
        long hours = (totalSeconds % 86400) / 3600;
        long minutes = (totalSeconds % 3600) / 60;
        long seconds = totalSeconds % 60;

        StringBuilder sb = new StringBuilder();
        if (days > 0) {
            sb.append(days).append("d ");
        }
        if (hours > 0 || days > 0) {
            sb.append(hours).append("h ");
        }
        if (minutes > 0 || hours > 0 || days > 0) {
            sb.append(minutes).append("m ");
        }
        sb.append(seconds).append("s");

        return sb.toString();
    }
}
