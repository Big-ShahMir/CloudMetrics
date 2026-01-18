# CloudMetrics Dashboard

A lightweight, real-time server monitoring dashboard built with Java Servlets and JSP. Designed for deployment on Apache Tomcat running on AWS EC2 instances.

![Java](https://img.shields.io/badge/Java-8+-orange)
![Servlet](https://img.shields.io/badge/Servlet-4.0-blue)
![Tomcat](https://img.shields.io/badge/Tomcat-9+-green)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

## Overview

CloudMetrics provides a clean, dark-themed dashboard for monitoring server health metrics in real-time. It uses only standard Java APIs (no third-party dependencies) to collect system information, making it lightweight and easy to deploy.

## Features

- **Real-time Metrics** — CPU usage, memory, disk space, and system uptime
- **Status Indicators** — Visual OK/Warning/Critical badges based on thresholds
- **Auto-refresh** — Dashboard updates every 5 seconds automatically
- **Responsive Design** — Works on desktop and mobile browsers
- **Zero Dependencies** — Uses only JDK standard libraries for metrics collection
- **Production Ready** — Non-blocking I/O, null-safe, with proper error handling

## Technologies

| Layer | Technology |
|-------|------------|
| Backend | Java 8+, Servlet API 4.0 |
| Frontend | JSP, JSTL, HTML5, CSS3 |
| Build | Apache Maven |
| Server | Apache Tomcat 9+ |
| Platform | Linux (AWS EC2) |

## Metrics Collected

| Metric | Source |
|--------|--------|
| CPU Usage | JMX `OperatingSystemMXBean` / `/proc/stat` |
| Memory | JMX `OperatingSystemMXBean` / `/proc/meminfo` |
| Disk Space | `java.io.File` |
| Uptime | `/proc/uptime` / `RuntimeMXBean` |
| Hostname | `InetAddress` / `/etc/hostname` |
| OS Info | `System.getProperty()` |

## Project Structure

```
├── pom.xml
└── src/main/
    ├── java/com/nextwork/app/servlet/
    │   └── SystemMetricsServlet.java
    └── webapp/
        ├── index.jsp
        └── WEB-INF/
            └── web.xml
```

## Run Locally

### Prerequisites

- JDK 8 or higher
- Apache Maven 3.5+
- Apache Tomcat 9+

### Build

```bash
# Clone the repository
git clone https://github.com/your-username/nextwork-web-project.git
cd nextwork-web-project

# Build the WAR file
mvn clean package
```

### Deploy

```bash
# Copy WAR to Tomcat
cp target/nextwork-web-project.war $CATALINA_HOME/webapps/

# Start Tomcat
$CATALINA_HOME/bin/startup.sh
```

### Access

Open your browser and navigate to:

```
http://localhost:8080/nextwork-web-project/dashboard
```

## AWS EC2 Deployment

### Quick Setup

1. **Launch EC2 Instance** — Amazon Linux 2 or Ubuntu recommended
2. **Install Dependencies**
   ```bash
   sudo yum install java-1.8.0-amazon-corretto tomcat -y   # Amazon Linux
   # or
   sudo apt install openjdk-11-jdk tomcat9 -y              # Ubuntu
   ```
3. **Deploy WAR**
   ```bash
   sudo cp nextwork-web-project.war /var/lib/tomcat/webapps/
   sudo systemctl restart tomcat
   ```
4. **Configure Security Group** — Allow inbound TCP port 8080

### Access

```
http://<ec2-public-ip>:8080/nextwork-web-project/dashboard
```

> **Note**: For production, consider using a reverse proxy (nginx/Apache) with HTTPS and restricting access via IAM or VPN.

## Configuration

### Servlet Mapping

The dashboard is accessible at `/dashboard` (configured in `web.xml`):

```xml
<servlet-mapping>
    <servlet-name>SystemMetricsServlet</servlet-name>
    <url-pattern>/dashboard</url-pattern>
</servlet-mapping>
```

### Status Thresholds

| Metric | OK | Warning | Critical |
|--------|-----|---------|----------|
| CPU | < 70% | 70-90% | ≥ 90% |
| Memory | < 75% | 75-90% | ≥ 90% |
| Disk | < 80% | 80-95% | ≥ 95% |

## License

MIT License — See [LICENSE](LICENSE) for details.

---

Built with ☕ Java and deployed on ☁️ AWS
