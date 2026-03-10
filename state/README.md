Files in this directory serve two purposes:

- tracked templates and documentation, such as `steer.md.example`
- untracked runtime state, such as:
  - `steer.md`
  - `last_message.txt`
  - `bootstrapped`

Why:
- `steer.md` should survive `git reset --hard`
- `last_message.txt` and `bootstrapped` are runtime artifacts

Typical setup:

```bash
cp state/steer.md.example state/steer.md
```
