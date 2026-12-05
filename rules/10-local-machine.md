# R-LOCAL: Cloud sessions using a local computer

- **R-LOCAL-1** When a cloud task needs the user's machine (local files, deploys, reviewing files, tools that exist only there, or commits signed with the user's key under R-GIT-7), call `list_computer_folders`, then `request_computer_folder`, without asking in chat first. The user approves the attach on their device.
- **R-LOCAL-2** If no folder is usable, name the computer, the folder and the reason. Then continue with the work that does not need the machine.
