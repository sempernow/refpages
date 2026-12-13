#  Fix Git CLI Failures in Restrictive Environments

## TL;DR

The 80% (non-sudo) solution

```bash
# Override the restrictive umask at internal objects
git config core.sharedRepository group
# Ignore mode-only changes
git config core.fileMode false
# Mark the repo folder as safe
git config --global --add safe.directory /path/to/repo
```

## Full How To

Resolving this requires addressing three distinct layers that commonly trigger failures in hardened RHEL/FIPS/SELinux environments: restrictive `umask`/permissions (`0700`/`0600`), Git's ownership security checks, and SELinux file contexts.

### 1. Fix File & Folder Mode Restrictions (0700 / 0600)

Hardened environments (like DISA STIG or CIS benchmarks often paired with FIPS) set a default `umask 0077`, forcing new directories to `0700` and files to `0600`. If multiple users, CI/CD runners, or service accounts interact with the repo, Git fails because `group`/`other` bits are stripped.

- Configure Git's `sharedRepository` setting. Run this inside the repository to **force Git to override the restrictive umask** for its internal `.git` objects and `refs`:
    ```bash
    git config core.sharedRepository group
    ```
    - Or use `'0660'` / `'0640'` for explicit octal permissions

- **Ignore mode-only changes** in Git (if forced by external hardening scripts). If a compliance daemon periodically resets working tree files back to `0600`/`0700`, *prevent Git from flagging every file as modified*:
    ```bash
    git config core.fileMode false
    ```
- Given elevated privileges, **Set the setgid bit** and default ACLs on the project folder. Ensure any new files or subdirectories created in the working tree inherit the group ownership and proper permissions rather than defaulting to `0700`/`0600`:
    ```bash
    grp='team-dev'
    repo=/path/to/repo
    sudo chgrp -R $grp $repo
    sudo chmod -R g+rwX $repo
    sudo find $repo -type d -exec chmod g+s {} +
    sudo setfacl -R -m d:g:$grp:rwX $repo
    ```
### 2. Bypass Git's "Dubious Ownership" Check

When directories are locked down to `0700` or owned by a specific service/root account, 
Git (>= 2.35.2) blocks commands if the executing user's UID does not strictly match the folder owner.

- *Mark the repository as safe* for the user or service account running the Git commands:
    ```bash
    git config --global --add safe.directory /path/to/repo
    ```
    - If running as a system service without a `$HOME` directory, 
    add it to `/etc/gitconfig` using `--system` instead of `--global`.

### 3. Fix SELinux Context Denials

Even with valid POSIX permissions (`0700`/`0600` owned by the right user), 
SELinux in Enforcing mode will block Git if a daemon 
(like Apache, Nginx, GitLab, or a Jenkins/systemd runner) 
tries to access a repository placed in a non-standard directory.
If given elevated privileges:

- Check for AVC denials to confirm SELinux is blocking the operation: 
    ```bash
    sudo ausearch -m avc -ts recent
    ```
- Apply the appropriate SELinux file context to the project directory, 
  e.g., `git_sys_content_t` or `httpd_sys_rw_content_t` 
  depending on what process runs Git:
    ```bash
    sudo semanage fcontext -a -t git_sys_content_t "/path/to/repo(/.*)?"
    sudo restorecon -RFv /path/to/repo
    ```
- Generate a targeted policy module if a custom service still gets blocked: 
    ```bash
    sudo ausearch -c 'git' --raw | audit2allow -M local_git_fix
    sudo semodule -i local_git_fix.pp
    ```

### 4. Note on FIPS Mode

FIPS mode itself does not restrict file permissions (`0700`/`0600`), nor does it block Git's internal SHA-1 object hashing (modern Git separates object hashing from cryptographic signing). However, FIPS will cause `git clone`, `fetch`, or `push` to fail if:

- You use SSH keys generated with non-FIPS algorithms (e.g., Ed25519 or weak RSA < 2048 bits). Switch to ECDSA (P-256/P-384) or RSA 2048/4096.
- Your remote HTTPS endpoint negotiates weak TLS ciphers.




---

<!-- 

… ⋮ ︙ - ● – — ™ ® © ± ° ¹ ² ³ ¼ ½ ¾ ÷ × ₽ € ¥ £ ¢ ¤ ♻ ⚐ ⚑ ✪ ❤  \ufe0f
☢ ☣ ☠ ¦ ¶ § † ‡ ß µ Ø ƒ Δ ☡ ☈ ☧ ☩ ✚ ☨ ☦ ☓ ♰ ♱ ✖  ☘  웃 𝐀𝐏𝐏 🡸 🡺 ➔
ℹ️ ⚠️ ✅ ⌛ 🚀 🚧 🛠️ 🔧 🔍 🧪 👈 ⚡ ❌ 💡 🔒 📊 📈 🧩 📦 🥇 ✨️ 🔚

# Markdown Cheatsheet

[Markdown Cheatsheet](https://github.com/adam-p/markdown-here/wiki/Markdown-Cheatsheet "Wiki @ GitHub")

# README HyperLink

README ([MD](__PATH__/README.md)|[HTML](__PATH__/README.html)) 

# Bookmark

- Target
<a name="foo"></a>

- Reference
[Foo](#foo)

-->
