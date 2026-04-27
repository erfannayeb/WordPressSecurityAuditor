# WordPress Security Auditor

A bash script that automates WordPress security checks against a target URL. It checks for common misconfigurations, exposed endpoints, and user enumeration — then runs a full WPScan at the end.

I built this as part of learning web application security and WordPress hacking. The checks are based on what I learned from the HTB Junior Cybersecurity Analyst path and my WordPress security course.

---

## What it does

1. Detects the WordPress version from the page source
2. Scans common WordPress endpoints and checks if they are exposed
3. Tries to enumerate usernames via the `?author=1` redirect
4. Checks if XML-RPC is enabled and exploitable
5. Runs a full WPScan enumeration for users, plugins, and themes

---

## Usage

```bash
chmod +x wp-audit.sh
./wp-audit.sh <url> <wpscan-api-token>
```

**Example:**
```bash
./wp-audit.sh http://localhost:31337 YOUR_TOKEN
```

Get a free WPScan API token at: https://wpscan.com/register

---

## Example Output

```
---------------- WORDPRESS INFO ----------------
[+] WordPress Version: WordPress 5.6

---------------- ENDPOINT SCAN ----------------
    [FOUND] /wp-admin/ (HTTP 302)
    [FOUND] /xmlrpc.php (HTTP 200)
    [FOUND] /wp-login.php (HTTP 200)
    [NOT FOUND] /wp-content/ (HTTP 404)
    [FOUND] /wp-includes/ (HTTP 403)
    [FOUND] /?author=1 (HTTP 301)

---------------- USER ENUMERATION ----------------
[FOUND] Username: admin

---------------- XML-RPC CHECK ----------------
[CRITICAL] XML-RPC is enabled and exploitable

---------------- WPSCAN FULL SCAN ----------------
[+] WPScan running...

[+] Scan complete. WPScan results saved to output_2025-01-15_14-32-01/wpscan.txt
```

---

## Endpoints checked

| Endpoint | Why it matters |
|----------|---------------|
| /wp-admin/ | Admin panel — should not be publicly accessible |
| /xmlrpc.php | Allows brute forcing without lockout if enabled |
| /wp-login.php | Login page — target for brute force attacks |
| /wp-content/ | Plugin and theme files — version info leakage |
| /wp-includes/ | Core WordPress files — should return 403 |
| /?author=1 | Reveals usernames via redirect |

---

## Requirements

- Linux / Kali Linux
- curl (`sudo apt install curl`)
- WPScan (`gem install wpscan` or `sudo apt install wpscan`)
- Free WPScan API token from https://wpscan.com/register

---

## What I learned building this

- How WordPress exposes its version in the HTML meta generator tag
- How the `?author=` parameter leaks usernames through redirects
- How XML-RPC works and why it is dangerous when enabled
- How to use `curl -I` to read HTTP headers and follow redirects
- How to use `sed` and `awk` to extract specific data from curl output

---

## Planned improvements

- Save endpoint scan results to the report file
- Add brute force check against wp-login.php using a small wordlist
- Add REST API user enumeration via `/wp-json/wp/v2/users`
- Add color-coded risk ratings (CRITICAL / HIGH / MEDIUM / LOW)
- Add a summary at the end showing total findings count

---

## Test environment

Tested against [DVWP (Damn Vulnerable WordPress)](https://github.com/vavkamil/dvwp) running locally in Docker.

```bash
git clone https://github.com/vavkamil/dvwp.git
cd dvwp
docker-compose up -d
./wp-audit.sh http://localhost:31337 YOUR_TOKEN
```

---

## Author

Erfan Nayeb Aghaei — CS Master's student, learning cybersecurity and penetration testing.
