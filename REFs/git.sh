#!/usr/bin/env bash
exit
# CHEATSHEET : https://training.github.com/downloads/github-git-cheat-sheet/ 
# GitHub Help https://help.github.com/
# Pro Git  https://git-scm.com/book/en/v2

## Git is a Distributed Version Control System (DVCS) 
## AKA Source Code Management (SCM) tool that features:
## - Content-Addressable Storage (CAS); an object store; 
##   A storage system where each object has a cryptographic hash (SHA-1 by default; else SHA-256).
## - Each local copy of a repo contains its full database. Hence "distributed".
##
## Git is a database, server, and client CLI that tracks the "what and when" of a code base (repo), 
## everywhere and always, all while many (concurrent) changes occur, each at their own local copy,
## any or all of which may be pushed to the repo's common data store (origin) at any time.

#############################
## Fork source to ours
git clone https://$srcHost/$srcAcct/$srcPrj.git
git remote rename origin upstream
git remote add origin git@$ourHost:$ourAcct/$ourPrj.git

#############################
## COMMON COMMANDs @ workflow
    mkdir ${REPONAME}          # create repo container                
    git init                   # create local repo
    git status                 # should be empty
    git add FILE1 FILE2        # add file(s) "-A" for all
    git rm FILE3               # Remove FILE3 from git AND local filesystem.
    git rm FILE4 --cached      # Remove FILE4 from git, but NOT from local filesystem.
    git status                 # Status of working copy of current branch
    git commit -am "a message" # Commit all changed (tracked) files at working copy of current branch
    git push                   # Push commit to origin (remote)

##########################
## CHECKOUT : AKA dispatch : a Branch, Commit, or File
    git checkout OBJECT # Swiss Army knife
    # Switch to local, else update from remote, else fail (create new requires -b) : detached HEAD if OBJECT is commit, tag or remote branch 
    git checkout $name  # If local exist, else clone of branch prior to command execution
    git switch $name    # Newer equivalent, but only for branches; a commit or tag requires --detach 
    # In full, setup remote tracking : Git sets this implicitly
    git checkout -b $name --track origin/$name
    git checkout -b $name origin/$name # Implicit : equivalent

########################
## FETCH : "always safe"
    # Download objects and update remote-tracking refs (origin/*); changes neither working copy nor local branches
    # https://stackoverflow.com/questions/292357/what-is-the-difference-between-git-pull-and-git-fetch
    # https://www.atlassian.com/git/tutorials/syncing/git-fetch 
    git fetch origin $name
    git fetch origin # all branches
    git fetch --all  # all remotes
    git fetch --dry-run 

    # Clone remote (repo) branch state into current local branch (NOT "safe")
    git fetch origin $name          # Needn't be same (branch or repo)
    git reset --hard origin/$name   # Overwrite local with remote
    # ... See RESET (below)

#########################################################
## PULL : fetch + merge (or rebase, per config settings).
    # Preserve local commits; merges remote changes into local working copy
    git pull origin $name 
        # Configure default behavior
        git config --global pull.rebase true

#########
## COMMIT 
    # One liner
    git add -u && git add . && git commit # Invokes editor to add commit message.
    # Else
    git commit -m 'Commit message'
    git commit --amend # Edit a (LOCAL) commit msg : invoke default editor.
    git commit --amend -m 'New message.' #... same, but in place.
    git rev-parse HEAD # hash of current state
    git rev-list HEAD  # hash list of all commits reachable from HEAD, most recent first; limit with -n $n
    # Conventional commit message:
    ####################################################################
    # <type>[(optional scope)][!]: <description having imperative tone>
    #
    # [optional body]       # Motivation and other context
    #
    # [optional footer(s)]  # Reference(s) or BREAKING CHANGE indicator
    ####################################################################
    # TYPES: 
    # feat:     A new feature is introduced to the codebase. (Correlates with MINOR in SemVer).
    # fix:      A bug fix is patched in the codebase. (Correlates with PATCH in SemVer).
    # docs:     Documentation-only changes.
    # style:    Changes that do not affect the meaning of the code (whitespace, formatting, etc.).
    # refactor: A code change that neither fixes a bug nor adds a feature.
    # perf:     A code change that improves performance.
    # test:     Adding missing tests or correcting existing tests.
    # chore:    A catch-all for changes to the build process or auxiliary tools and libraries.

## DIFF : Compare  
    git diff origin/$br $br # Diff origin v. local of $br
    git diff HEAD           # Diff working v. last commit 

##################
## Merge v. Rebase 
    # - Merge  : A public tool for integrating finalized work into the shared codebase.
    # - Rebase : A private tool to clean/organize your *unpublished* work before sharing it.

########################################################
## Rebase *your* history, then merge into *the* history.
    # These AFFECT ONLY THE FEATURE branch:
    # - Frequently rebase your feature branch onto target (e.g., main) to stay up-to-date, 
    #   and to resolve conflicts *incrementally*.
    # - Rebases local feature onto current main : feature/x history is appended to tip of main.
    
    # Rebase onto tip of main:
        # 1. Working on feature ...
        git checkout feature/x
        # 2. Every day (or several times a day) pull in new changes from main (of origin)
        git pull --rebase origin main
            #... which does:
            git fetch origin
            git rebase origin/main

        # If configured:
        git config --global pull.rebase true
        # Then need only:
        git checkout feature/x
        git pull origin main ## Does --rebase per the config setting

    # Rebase onto self : Squash current onto former self : Cleanup local history of a branch
        git rebase -i main      # Choice 1. Squash *all* commits unique to feature/x (while on it); also rebases onto main
        git rebase -i HEAD~$n   # Choice 2. Squash the most recent n commits of *current* branch to its (n+1)th back from HEAD

#########
## Squash
    # Same effect as rebase, but different mechanics
    # Squash last 3 commits without rebase
    git reset --soft HEAD~3
    git commit -m "Squashed last 3 commits"

    # Use `git reset --soft` for quick local squashes you haven't pushed.
    # Use `git rebase -i` when you want to:
    # - Keep original commit messages
    # - Have more control (some squash, some keep)
    # - Squash non-consecutive commits

    # Squash branch down to one (new) commit, keeping only the newest.
    git reset $(git commit-tree HEAD^{tree} -m "Init")

############################################
## MERGE source (feature) into target (main) 

    # 1. Create feature from tip of main
    git checkout main
    git pull
    git checkout -b $feature
    # ... work, then ...
    git add .
    git commit -m "$message"

    # 2. Merge feature into main : Keeps the work of both; feature wins wherever they conflict
    git checkout main
    git pull
    git merge -X theirs $feature
    # ... test, then ...
    git push

    # 3. Delete the merged feature branch
    git branch -d $feature

## Merge source (of another project) into target
    git clone $target
    cd /to/target/project
    git remote add upstream $source_url
    git fetch upstream $source_branch
    git checkout -b $new_target_local_branch
    git merge upstream/$source_branch # If no common history, then add --allow-unrelated-histories
    git push -u origin $new_target_local_branch

################################################################
## REBASE source branch onto target, then merge back into target
    ## ours/theirs flips meaning : ours is branch rebasing into; theirs is working branch
    # Pattern for clean history
    # A fast-forward merge with clean, linear history; no merge commits, no forks, no clutter.
    git checkout $source
    git pull
    git rebase $target # Affects only source branch; commit history is linear

        # On conflict, resolve as with merge, but added --continue
        vi $conflicted_file 
        git add $conflicted_file
        git commit 
        git rebase|cherry-pick|revert --continue

    # test, then merge source into target:
    git checkout $target
    git merge $source  # "Updating..." so target commit is that of latest source; Fast-forward
    git push origin $target # Push the merge

    ## When local is BEHIND/DIVERGED from remote, ...
    git checkout $branch
    git pull    # Fail: "You have divergent branches and need to specify how to reconcile them."
    git status  # Any changes (staged)?
    git reset   # Unstage if so 
    ## Option A if want remote to OVERWRITE LOCAL
    git fetch origin
    git reset --hard origin/$branch # Destroys all local changes
    ## Option B. If want to PRESERVE LOCAL changes : UNCOMMITTED only; reset destroys local commits. To keep those: git pull --rebase
    git stash           # Stash local
    git fetch origin
    git reset --hard origin/$branch
    git stash apply     # Merge local stash into the working copy; may conflict.

    # REBASE feature branch such that its history follows main
    git checkout feature
    git rebase main
    # Use interactive rebase to squash (all) source commits, else all are preserved.
    git rebase -i $target 

#######
## HELP 
    git help VERB    # big help; html if so @ git config
    git VERB --help  # big help
    git VERB -h      # small help; options for VERB
    man git-VERB     # man page for verb AKA porcelain (high-level) command.

###############
## CLONE a repo  
    # TL;DR
    git clone git@gitlab.com:$account/$project.git
    # Details
    git clone ${PROTO}://${REPO_URI}.git                # TO ./REPONAME
    git clone ${PROTO}://${REPO_URI}.git ${FOLDER}.git  # TO a specific (new) local FOLDER
    git clone --branch ${BR} ${PROTO}://${REPO_URI}.git # Checkout BRANCH instead of the remote's default 
    # Shallow : 1 commit only (most recent)
    git clone --depth=1 --branch=master ${REPO_URI}.git  # shallow; history of commits = 1
    # Git PROTOCOLs (SSH|HTTPS)
    git clone ssh://[user@]server/project.git    # ssh 
    git clone [user@]server:project.git          # ssh : scp-like syntax; NOT valid with ssh:// prefix
    git clone https://[user@]server/project.git  # https
    git clone git://server/project.git           # git : often fastest, but NEITHER encrypted NOR authenticated

    cd $project

    # Add origin : SSH mode (Already exists if cloned; then use `git remote set-url origin ...`) 
    git remote add origin git@${server}:${path}.git

    # SSH login sans creds prompts : User is *always* "git", not your username
    ssh -T -i $keypath git@${server} # Must use -T (no TTY), else exit code 255

    # Git host user's FPRs (used to validate)
    curl -s https://$host/$account.keys |ssh-keygen -lf -
        # Git host user's public keys 
        curl https://$host/$account.keys
        # @ GitHub
        curl https://github.com/$account.keys
        curl https://api.github.com/users/$account/keys    # API : JSON response body
        #> {id: number, key: string, created_at: string, last_used: string}
        # @ GitLab
        curl https://gitlab.com/$account.keys
        curl https://gitlab.com/api/v4/users/$account/keys # API : JSON response body
        # [{id: number, title: string, created_at: string, expires_at : string, last_used_at: string, key: string, usage_type: string}]

    # Push (securely)
    git push -u origin main # initial : -u, --set-upstream
    git push    

    # CLONE a FOLDER of a repo 
    
        # Easy way : SVN : export : NOT @ GitHub, which removed SVN support 2024-01-08
        svn export $path/trunk/$folder
        
        # Else : Git : Sparse Checkout
        git clone --filter=blob:none --sparse $url $path
        cd $path
        git sparse-checkout set $folder # Includes files (only) of root folder
        # Else the older, manual way 
        git init $path
        cd $path
        git remote add origin ${proto}${server}:${acct}/${prj}.git
        git config core.sparsecheckout true
        echo "finisht/*" >> .git/info/sparse-checkout
        git pull --depth=1 origin master

#################
## INIT a PROJECT
    mkdir $prj 
    cd $prj
    vim .gitignore      # Create/Edit 
    git config --list   # Get config
    # Set default branch name of new repos
    git config --global init.defaultBranch $name
    # Initialize
    git init --initial-branch=$name
    # Add local config k-v
    git config user.project ${PWD##*/}
    # Order matters:
    git add -u
    git add .
    git commit -m "Init @ $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
    
    # Commit pattern:
    git add -u && git add . && git commit -m "$msg @ $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
    
    # Add origin : SSH mode 
    git_at_host=gitlab # If so conf'd @ ~/.ssh else, e.g., git@gitlab.com (*not* $USER@)
    git remote add origin $git_at_host:$(git config user.account)/$prj.git
    # SSH login 
    ssh -T -i ~/.ssh/gitlab_$(git config user.account) $git_at_host
    # Push
    git push origin $name

    # Set network params for SSH mode
    proto='git@'
    server='gitlab.com' # Domain name of the Git-server host
    path="$(git config user.account)/$(git config user.project)"
    keypath=~/.ssh/${server%.*}_$(git config user.account)

###########
## BRANCHes 
    # Lists all branches (remote and local)
        git branch -a

    # ADD a new branch ("branch").
        git branch $name

    # DELETE a branch.
        git branch -d $name             # Local
        git push origin --delete $name  # Remote

    # RENAME a branch.
        git branch -m $old $new

    # EDIT/ADD branch DESCRIPTION (@ text editor)
        git branch --edit-description $name
        #  VIEW the description 
            git config branch.$name.description
            # Does NOT display per listing @ `git branch`. Script to do so:
            # https://github.com/bahmutov/git-branches/blob/master/branches.sh 

########################################################
## SEARCH for content against (all) files of the project
    git grep PATTERN [PATH]  # e.g., ...  
    git grep 'terminal.*' -- '*.go'  # find all occurrences of 'terminal.*' in all .go files
    git grep -e 'foo' --and \( -e bar --or -e baz \)  # Lines having "foo" and ("bar" or "baz")
        # Prepend line numbers @ grep search
        git config --global grep.lineNumber true  

## ORPHAN / NEW / EMPTY
    ## Scenario 1. Create a new branch having CURRENT-BRANCH CONTENT yet NO COMMIT HISTORY
        git checkout --orphan $new  # Has no commit history
        git add -A                  # Add all content of checkout's source branch.
        git commit -m "Clone of source branch yet 1st commit."
    ## Scenario 2. Create a new EMPTY branch
        git checkout --orphan $new # New branch has no commit history
        git rm -rf . # Remove all Git-tracked folders and files; affects only
        git commit --allow-empty -m "First commit of this branch, which contains nothing."

## LOCAL WORKFLOW 
    # 1. Create feature branch
    git checkout -b $feature # create AND checkout temp development branch
    # 2. Do work : Many commit okay, but DO NOT PUSH any.
    # 3. REBASE interactively:
    # If you had 5 commits, then "HEAD~5" to squash all into one:
    git rebase -i HEAD~5
    #... in the editor, set the oldest (1st-listed) commit to "pick" and all others (below) to "squash" ("s")

    # Programmatically:
    git add -A;git commit -m 'x'
    # Rebase onto main, then squash only the commits unique to feature
    git rebase $main
    git rebase -i $main 
    # Example command+syntax @ vim (automatic edit, during rebase) 
    :2,7s/pick/s/g  #... to squash commits 2-7
    git checkout $main
    git merge $feature # Fast-forward; no merge commit

## CI/CD WORKFLOW 
    # MODIFY @ feature branch, NOT master branch  
        git checkout -b $feature  # i.e., clone master and modify that,  
        git add . ; git commit -m 'feature'  
        git push [origin $feature]  # push to feature (creates on push)  
        # Create Pull Request (PR) @ GitHub repo webpage  
            # Repo > Pull requests (tab) > "New pull request" (button)  
            # > "base:master <= compare:devel"  (dropdown-menus)  
            # > Create pull request  (button)  
        # Wait for (Travis) test to report success
            # Travis runs test, but no deploy, since it's not the master branch. 
            # (Is okay to instruct Travis to build only on PR).
        # Merge PR (into master) @ GitHub repo webpage
            # Repo > "Pull requests"  (tab) > Conversation >   
            # "Merge pull request"  (button)  
        # Is okay to delete feature branch afterwards.  
    # push ONLY to PUBLISH  
        # local versioning is per branching; checkout temp/disposable branches,  
        # as needed, and/or use an out-of-band copy/versioning process  
        # SQUASH (REBASE) when "done":  
            git add -A ; git commit -m 'x'  
            git rebase -i master # Only the commits unique to this branch  
            # vi command syntax, @ auto-edit, during rebase process:  
            :2,7s/pick/s/g  # E.g., to squash commits 2-7;  
            # That is, ALWAYS leave the first (top) as 'pick'; change all others to 's'.  

## RESTORE file mod times (mtime) of all files (after git ... destroys them)
    # https://stackoverflow.com/questions/2458042/restore-a-files-modification-time-in-git/22638823#22638823 
    git log --pretty=%at --name-status \
        |perl -ane '($x,$f)=@F;next if !$x;$t=$x,next if !defined($f);next if $s{$f};$s{$f}=utime($t,$t,$f) if $x=~/[AM]/;' 

## TAG : Used @ Golang Modules  https://git-scm.com/book/en/v2/Git-Basics-Tagging 
    tag=v1.2.3                  # Go modules require the "v" prefix
    git tag                     # List tags
    git tag -l "v1.2*"          # List per filter
    git show $tag               # Show tag-related info 
    # DO : Create AFTER commit  
    git tag -a $tag $commit -m "$msg"   # Annotated Tag
    git tag $tag $commit                # Lightweight Tag
    # DON'T : Create BEFORE commit 
    git tag -a $tag -m "$msg"   # Annotated Tag
    git tag $tag                # Lightweight Tag
    # push EXPLICITLY; Tags are NOT pushed by normal `git push ...` 
    git push origin $tag    # Push this one tag to remote repo.
    git push origin --tags  # Push ALL tags to remote repo.
    # Delete 
    git tag -d $tag                  # Delete local
    git push origin --delete $tag    # Delete remote 
    git push origin :refs/tags/$tag  # Delete remote; equivalent
 
## FILESYSTEM COMMANDs  
    git mv foo.bar baz.bar          # Renaming a file.  
    git mv foo.bar ./foo/baz.b      # Moving a file.  
    git mv -f fileA fileB           # Replaces a file.  

## Git content
    # List Tracked Files in the Repository (in HEAD)
    git ls-tree -r HEAD --name-only # List content of a tree object; recurse (-r)
    # List Untracked files
    git ls-files --others   # All untracked
    git ls-files --others --exclude-standard # Any not of .gitignore 
 
## REMOTEs (ORIGIN/UPSTREAM); TRACKED BY LOCAL branch(es)
    # origin    # REMOTE repo associated with the local/current/working/tracking folder
    # upstream  # Original repo if remote is FORK, else origin.
    # See "ADD UPSTREAM" section for fork corroboration.
    git remote -v  # Print remote(s) incl protocol (mode)
    # READ loacl config setting for remote 
    git config --get remote.origin.url # ${PROTO}://${REPO_URI}.git 

## REMOTE-TRACKING branches

    # New branch workflow
    git checkout -b $bname      # Create a new branch and switch to it
    #... do work and commit/rebase, whatever ...
    git push -u origin $bname   # Push to upstream and set upstream tracking for future push
    
    # Existing branch that is not configured to an upstream
    git branch --set-upstream-to=origin/$bname $bname

    # SET/CHANGE remote URL per PROTOCOL/MODE  
    acct=$(git config user.account || echo FAIL) 
    ## Note at SSH mode, if the Git host is configured @ ~/.ssh/config, 
    ## then replace "git@github.com" with just the NAME declared at that `Host NAME`.
    ## E.g., if ssh config has `Host gitlab`, then use: `git ... origin gitlab:${acct}/...`
    git remote set-url origin git@github.com:${acct}/${PWD##*/}.git     # SSH mode
    git remote set-url origin https://github.com/${acct}/${PWD##*/}.git # HTTP mode
    # ADD remote ORIGIN per PROTOCOL/MODE
    git remote add origin git@github.com:${acct}/${PWD##*/}.git         # SSH mode 
    git remote add origin https://github.com/${acct}/${PWD##*/}.git     # HTTP mode
    # ADD UPSTREAM (to corroborate @ FORK) 
    git remote add upstream https://github.com/$original_acct_slash_repo.git
    # REMOVE upstreams
    git remote rm upstream  # remove the remote named "upstream"
    # VERIFY/SHOW remote(s)
    git remote -v 

    git ls-remote   # Show remote url + commit
    origin/master   # The (default) REMOTE-tracking branch for LOCAL master branch 
    # SHOW remote-tracking; what's tracking what 
        git remote show origin   
        git branch [-v]  # show local branches [verbose] 
        git branch -a    # show all; local + REMOTE 
        git branch -r    # show REMOTEs 
        # e.g., ...
            remotes/origin/HEAD -> origin/master  # the default clone branch 
            ...

######
## LOG 
    git log --oneline     # succinct list
    git log -n $N         # last $N commits
    git log -p            # differences per commit; detailed
    git log --stat -n $n  # differences per commit; summary
    git log --merges      # only commits of merges
   
    git log --oneline --decorate --all --graph
    git log --pretty=format:"%h - %an, %ar : %s" # https://git-scm.com/book/en/v2/Git-Basics-Viewing-the-Commit-History#pretty_format
 
    git reflog      # HEAD and branch references
    git shortlog    # commits reachable from HEAD, grouped by author
    git shortlog -s # Number of commits per author

##################################################################################
## REVISION SELECTION  https://git-scm.com/book/en/v2/Git-Tools-Revision-Selection
    # show revision 
        git log --pretty=oneline  # show list of all revisions
        git show hhhhhhh          # by its (partial) hash
        git show branchName       # by its branch name

####################################
## ROLLBACK (REVERT) to PRIOR commit 
    # TEMPORARY
    git checkout $commitSHA1  # TEMPORARY; "detached HEAD" state
    git checkout -            # End that temporary "detached HEAD" checkout 
    # DO not commit changes while in this state. 

    # PERMANENT
    git checkout $commitSHA1 .   # Restore all files of that commit; files added since then remain.
    git restore --source=$commitSHA1 --staged --worktree . # Same, but also removes (tracked) files added since. 
    # Execute @ git project root. If @ sub dir, then changes only that
    # Else CAN commit thereafter.

    # UNDO if BEFORE commit (of this rollback).
    git reset --hard  # Undo 

##################################
## ROLLBACK (hard) to PRIOR commit 
    git reset --hard HEAD         # To the most recent commit
    git reset --hard HEAD~10      # 10 commits back
    git reset --hard $commitSHA1  # Specify per hash (hex) of the commit

#########################################################
## RESET : Branch Re-pointing : Promote source to target, 
    # so target is bit-for-bit identical to source (incl history)
    # "This (target) is a release commit : Don't care how we got there."
    git checkout $target        # Switch to target branch (Move HEAD to target)
    git reset --hard $source    # Make target point to source's commit
    git push --force            # Force update remote target to match local; 
                                # --force-with-lease would fail safely if others pushed to target since

#########################
## META / IGNORING FILES 
    .gitignore
        **/assets/* # ignore all /assets/ subfolders; 
    .gitattributes  # file @ root to inform, e.g., ...
        # used to FIX GitHub's mis-reporting of LANGUAGE 

######################
## CONFIG : READ/WRITE
    # Default: list all; locals are last
    # (Since v2.46, these forms are deprecated in favor of subcommands: git config list|get|set|unset)
    git config --list [--system|--global|--local] 
    # Get/Set config k-v 
    git config [--global] user.name "YOUR NAME"
    git config [--global] user.email "YOUR_EMAIL"
    # Add new k-v pair
    git config --add any.foo "bar value"

    # SEE : 3 levels of config      
    .git/config     # per repo    : --local
    ~/.gitconfig    # per user    : --global
    /etc/gitconfig  # per system  : --system

        # --system @ Git bundled with GitHub Desktop (app version varies)
        "%USERPROFILE%\AppData\Local\GitHubDesktop\app-0.7.2\resources\app\git\mingw64\etc"
        # --global @ Git-for-Windows
        "%USERPROFILE%\.gitconfig"
        # --global @ Cygwin 
        "~/.gitconfig"
        # --system @ Git-for-Windows
        "%ProgramFiles%\Git\etc\gitconfig"

    git config --global push.default current  
    # so, ... 
    git push -u # infers `git push -u origin current-branch`

    # Global gitignore 
    git config --global core.excludesfile  '~/.gitignore_global'

    # set editor
    # Precedence: $GIT_EDITOR, core.editor, $VISUAL, $EDITOR [UNSET @ Cygwin], else compiled default (usually vi)
    git config --global core.editor vim
    git config --global core.editor "'C:/Program Files/Notepad++/notepad++.exe' -multiInst -nosession"

    # git diff : spaces-per-tab; set to 3 (it uses less utility)
    git config --global core.pager 'less -x1,4'

    # set line-endings 
    # Linux/Mac
    git config --global core.autocrlf input
    git config --global core.safecrlf true
    # Windows
    git config --global core.autocrlf true
    git config --global core.safecrlf true
    # Mingw64 (Git-for-Windows) + Cygwin 
    git config --global core.autocrlf false
    git config --global core.safecrlf false  # else, on 'git add...', err:
        "fatal: LF would be replaced by CRLF in README.md"

    # Help [also @ irc.libera.chat, #git]
    git help <verb>
    git <verb> --help
    man git-<verb>

    git config --list
    git help config

    git config --global user.name "John Doe"
    git config --global user.email johndoe@example.com

###########################################################
## SSH PKI SETUP : https://docs.gitlab.com/ee/user/ssh.html 
    # Generate key pair
    ssh-keygen -t ed25519 -C "$(git config user.email)" -f $keypath

    # Re(Set) passphrase 
    ssh-keygen -p -P $old -N $new -f $keypath

    # Fingerprint (fpr)
    # Show fpr of any key (public/private have common fpr)
    ## -v show visual in addition to the hash.
    ssh-keygen [-E md5|sha256(default)] -l[v] -f $keypath
    # Show fpr of (remote) host(s) : VALIDATE host ON FIRST CONNECT : Compare with those published by the host's owner
    ssh-keyscan $host |ssh-keygen [-E md5|sha256(default)] -l[v] -f -

    # Copy/Paste user's PUBLIC key (*.pub) to remote:
    # Web GUI @ https://gitlab.com/-/user_settings/ssh_keys

    # LOGIN : Create SSH tunnel for Git traffic (Must disable TTY/PTY allocation; -T) 
        ssh -Ti $keypath git@github.com # -v[v[v[v]]]; verbosity (levels)
        ssh -T gitlab # If ~/.ssh/config has "Host gitlab" having "IdentityFile ~/.ssh/gitlab_acct_foo"
        # Optionally setup git config : Requires Git 2.10+
        git config core.sshCommand "ssh -o IdentitiesOnly=yes -i $keypath -F /dev/null"

###########################################################
## BUNDLE : git bundle : Migrate repo : Capture as ONE FILE
    # 1. Create bundle file from source host.
    git bundle create $repo.bundle --all # All branches (refs) and tags
    # 1.b. Verify bundle (if at source repo) : Full check: format, prerequisites, coverage
    git bundle verify $repo.bundle 
    # 1.c List bundle content (from anywhere) : Smoke test the bundle
    git bundle list-heads $repo.bundle 
    # 2. Clone (Extract from) bundle and push to destination host.
    git clone --bare $repo.bundle $repo.git # Else (sans --bare) only the default branch is local, so only that is pushed
    cd $repo.git
    git remote set-url origin https://$new_host/$repo.git
    # If "Host githostx" params declared at ~/.ssh/config, then ...
    git remote set-url origin githostx:$repo.git #... using SSH mode.
    git push origin --all
    git push origin --tags

    # Other git operations on a *.bundle
    # Clone a repo from local bundle (instead of from remote origin)
    git clone $repo.bundle $repo  # Clone a repo from bundle
    # Fetch (not merge) updates from bundle
    git fetch ../$repo_updates.bundle main
    # Pull latest from bundle's main; merging it into current branch.
    git pull ../$repo_updates.bundle main

###################################################################
## MIRROR : git clone --mirror : Use to mirror, sync, backup a repo
    # 1. From source
    git clone --mirror host1:$repo.git # --bare instead here does about same (less ancillary objects)
    # 2. To destination 
    cd $repo.git
    git remote set-url origin host2:$repo.git
    git push --mirror origin 

###############################################
## BARE : git clone --bare : Use to host a repo
    # Like mirror, but only branches and tags, and sans fetch refspec, so `git fetch` does not update its branches.
    # - At host2
    git clone --bare host1:$repo.git 
    cd $repo.git            # Contains the database and meta only; all packed away
    git show-ref            # list all references; branches, tags, ...
    git ls-tree -r $branch  # List all content (paths) : repo_sub_dir/sub2/fname.ext

    #################
    ## HOST Git repos 
        # 1. At the Git host (git01.lime.lan)
        # Setup : RUN AS root
        # - Idempotent 
        dnf install -y git
        alt=/srv/git
        id git || adduser --system --shell /usr/bin/git-shell --create-home --home-dir $alt git
        # --system: system account (UID < 1000)
        # --shell git-shell: disables login shell, and restricts SSH to server-side Git commands only.
        # --home-dir /home/git : Sets user's HOME dir 
        # Configure a non-standard ($alt) HOME for local user that SELinux treats as it would those of /home
        seVerifyHome(){
            ## Verify SELinux fcontext EQUIVALENCE
            sudo semanage fcontext --list |grep "$1" |grep "$1 = /home"
        }
        export -f seVerifyHome
        seVerifyHome $alt || {
            ## Force SELinux to accept SELinux declarations 
            ## REGARDLESS of current state of SELinux objects at target(s)
            sudo semanage fcontext --delete "$alt(/.*)?" 2>/dev/null # Delete all rules; is okay if no rules exist.
            sudo restorecon -Rv $alt # Apply the above purge (now).
            ## Declare SELinux fcontext EQUIVALENCE : "$alt = /home"
            sudo semanage fcontext --add --equal /home $alt
            sudo restorecon -Rv $alt # Apply the above rule (now).
        }
        # Make the repos root and SSH dirs for user git
        sudo -u git mkdir -p $alt/{repos,.ssh}
        sudo -u git touch $alt/.ssh/authorized_keys
        sudo -u git chmod 700 $alt/.ssh
        sudo -u git chmod 600 $alt/.ssh/authorized_keys
        # SSH-mode setup : The git admin appends clients' key(s) to authorized keys file of this Git host (git@host)
        cat $public_key_of_client |sudo -u git tee -a $alt/.ssh/authorized_keys
        # Add content                                                   Use Case
        # -----------                                                   --------
        sudo -u git git init --bare    $alt/repos/$repo.git             # New, empty repo
        sudo -u git git clone --bare   https://example.com/$repo.git $alt/repos/$repo.git # Existing repo : Branches and tags only
        sudo -u git git clone --mirror https://example.com/$repo.git $alt/repos/$repo.git # Existing repo : All refs; can sync by `git remote update`
        # Test local access 
        sudo -u git git-upload-pack /srv/git/repos/$repo.git  #...hangs; ok.
        # Test ssh access
        ssh -Ti $client_key git@$(hostname -f) "git-upload-pack '/srv/git/repos/$repo.git'"

        # 2. At remote client(s) : `git clone|pull|push|... `
        ssh -T git@$host 'git --version'                  # Smoke test access : "unrecognized command" is success; git-shell refuses all but Git's server-side commands
        git ls-remote git@$host:/srv/git/repos/$repo.git # List content
        git clone git@$host:/srv/git/repos/$repo.git      # Clone repo from the host (origin)


#######
## META
    # Git Concepts   https://zwischenzugs.com/2018/03/14/five-key-git-concepts-explained-the-hard-way/
        # Reference: Git objects; a string that points to a commit, tag, or remote.
        # 4 main types:
        HEAD                # Your bookmark at an object (branch/reference-obj) 
        Tag                 Static reference to a commit
        Branch              Dynamic reference that moves with HEAD
        Remote Reference    To code that is elsewhere 

        # ORIGIN : origin is the default name (not a keyword) for the REMOTE repo cloned from. 
            origin  # Declared, usually during project setup: `git remote add origin $url.git`

        # Plumbing (lower-level) commands
            git ls-tree -r HEAD --name-only # List all files of HEAD 
            git ls-files # Files in index (tracked)

        # Git Internal Environment Variables
        ## https://git-scm.com/book/en/v2/Git-Internals-Environment-Variables


##########################
## Branch name conventions
    # prefix/description
        # feature/sso-domain-users
        # bugfix/channel-id-type-mismatch
        # hotfix/user-info-leak
        # chore/upgrade-to-apiv2
        # docs/edit-tos-intro

##########
## Windows
    winpty bash  # mintty at Git for Windows; sets up a TTYa

########
## LGTHW : https://zwischenzugs.com/2018/03/14/five-key-git-concepts-explained-the-hard-way/

repo=d1
file1=f1
master=master
feature=feature/x

echo === TEARDOWN;temp;rm -rf ${repo:-___REPO_UNSET___};rm -rf ${repo:-___REPO_UNSET___}clone

mkdir -p $repo
cd $repo

## Reference

git init -b $master
echo 1 > $file1
git add $file1
git commit -m c1
git log --oneline --decorate --all --graph

git branch $feature
git tag t1
git log --oneline --decorate --all --graph

echo 2 >> $file1
git commit -am c2           # HEAD of master now at c2

git switch $feature
git log --oneline --decorate --all --graph

echo 3 >> $file1
git commit -am c3           # HEAD of feature now at c3
git log --oneline --decorate --all --graph

## Detached HEAD

git checkout t1             # ((t1)) : 'detached HEAD' state; HEAD at object having no active branch
git log --oneline --decorate --all --graph

git switch -c branch-of-c1  # (branch-of-c1) : HEAD now has an active branch; is no longer 'detached HEAD' state.
git log --oneline --decorate --all --graph

## Remote Reference

cd ..
git clone $repo ${repo}clone    # Create clone of (local) repo, which has HEAD at branch-of-c1
cd ${repo}clone
git remote -v
git log --oneline --decorate --all --graph  # HEAD follows that of origin/branch-of-c1, so at c1
git branch -a

git switch master           
git log --oneline --decorate --all --graph  # HEAD follows that of origin/master, so at c2
git branch -a

cd ../$repo
git switch master
echo change_at_origin >> $file1
git commit -am 'c4 : Change at origin' 
git log --oneline --decorate --all --graph  # HEAD of master now at c4; HEAD of feature remains at c3.

cd ../${repo}clone   
git fetch origin                            # Fetch remote objects *not* already here (some refs remain obsolete); does *not* affect local state 
git log --oneline --decorate --all --graph  # c4 added, but HEAD remains where it was, at c2, *behind* origin/master

## Fast Forward

git merge origin/master                     # Fast-forward; simply move HEAD from c2 to c4 of same tree/history
git log --oneline --decorate --all --graph  # HEAD is now at c4, again following origin/master

## Rebase

cd ../$repo
git status
echo rebase_at_origin >> $file1
git commit -am 'c5 : Rebase at origin'
git log --oneline --decorate --all --graph  # HEAD of master now at c5 (yet clone hasn't fetched this change, so )

cd ../${repo}clone 
file2=f2
echo rebase_at_cloned >> $file2                                 # This repo has yet to fetch c5                 
git add $file2                                  
git commit -m 'c? : Rebase at cloned : new file ('"$file2"')'   # HEAD of master at c?, divered again from origin/master
git fetch origin
git rebase origin/master                    # re-base : Move a set of commits to another commit

git remote set-head origin -a               # Safe (sets only the local ref origin/HEAD) fix to Git quirk (fails to update origin/HEAD); 
                                            # Clone now sees origin/HEAD at c5

# 1. By default, git fetch does not update symbolic refs like origin/HEAD. This is a long-standing quirk of Git.
#    Since v2.48, fetch creates origin/HEAD if missing, but does not update an existing one unless configured (remote.origin.followRemoteHEAD).
# 2. Divergence of clone from origin will remain until conflicts resolved on git pull/push; seen by git status too.
