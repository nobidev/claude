# R-STATUS: Final status line

- **R-STATUS-1** The last line of a task's final message is exactly one bold status line. Intermediate updates and simple questions and answers do not get one.
  - Put a short list of done and remaining items **above** the status line.
  - Pick one of these exact strings (done; waiting for <event>; in progress; blocked: <reason>):
    - `**Trạng thái: ✅ Hoàn thành**`
    - `**Trạng thái: ⏳ Đang chờ <sự kiện>**`
    - `**Trạng thái: 🚧 Đang làm**`
    - `**Trạng thái: ❌ Bị chặn: <lý do>**`
