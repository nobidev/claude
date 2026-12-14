# Runbook: generate a password in the browser

Implements R-BROWSER-6, R-BROWSER-7, R-BROWSER-8, R-BROWSER-4 and R-SEC-1.

Approval points: the prerequisites (setting the password and, for a new account, creating it, which is an external write under R-PERM-3) and step 7 (submitting).

## When to use
- The user asks you to create or change the password of an account in the linked browser (Claude in Chrome or the built-in browser). For a new account (a sign-up, or a new user, sub-user or service account), the user sets the password (R-BROWSER-6): the fill script in step 4 is never used.

## When not to use
- Signing in with an existing password: use R-BROWSER-7.
- Passwords outside a browser form, such as API keys, database users or server accounts.

## Prerequisites and inputs
- The user's approval to set or change the password of `<account>` on `<site>`, to create the account if it is new, and to submit the form.
- Site access for `<site>` (R-BROWSER-5).
- The user has a password manager: the browser's own, or another one.
- No GIF recording runs during this runbook.

## Placeholders in the scripts
Replace `'<new-password-field>'`, `'<confirm-field>'` and `'<submit-button>'`, including the quotes, with either:
- a CSS selector string that matches exactly one element, for example `'#new-password'` or `'input[name="password"]'`; or
- the index number from the structure script: `i` for fields, `j` for buttons.

If there is no confirmation field, remove `, '<confirm-field>'` from `FIELDS`. Nothing else may be changed, except `LENGTH` and `SYMBOLS` as their comments say.

## Steps
1. **Read the form structure, before any password field holds a value.** Do not use `read_page`, `find` or `form_input` on this page (R-BROWSER-8). Run this script with the JavaScript tool; it returns attributes, labels and button texts, never field values:
   ```js
   (() => {
     const ownText = (el) => (el ? Array.from(el.childNodes).filter((n) => n.nodeType === 3).map((n) => n.textContent).join(' ') : '');
     const short = (s) => (s || '').replace(/\s+/g, ' ').trim().slice(0, 60) || null;
     const inputs = Array.from(document.querySelectorAll('input')).map((el, i) => ({
       i,
       id: el.id || null,
       name: el.name || null,
       type: el.type,
       autocomplete: el.autocomplete || null,
       maxLength: el.maxLength,
       disabled: el.disabled,
       readOnly: el.readOnly,
       label: short(ownText(el.labels && el.labels[0]) || el.getAttribute('aria-label') || el.placeholder),
     }));
     const buttons = Array.from(document.querySelectorAll('button, input[type=submit], input[type=button]')).map((el, j) => ({
       j,
       tag: el.tagName.toLowerCase(),
       type: el.type || null,
       id: el.id || null,
       text: short(el.tagName === 'INPUT' ? el.getAttribute('value') : el.textContent),
       disabled: el.disabled,
     }));
     return { inputs, buttons, iframes: document.querySelectorAll('iframe').length };
   })();
   ```
   From the result, choose:
   - the new-password field and, if there is one, the confirmation field;
   - the submit button.

   Never choose the current-password field (`autocomplete` containing `current-password`, or labelled as the current password). Note any maximum length (`maxLength`) and the site's stated requirements from `get_page_text`.

   Verify: each choice identifies exactly one element. If not, see "When a step fails".
2. **Current password (change forms only).** Ask the user to enter the current password themselves, or to pick it from the browser's autofill. Never type it (R-BROWSER-7).
3. **Prefer the browser's own generator.** Ask the user to click into the new-password field. If the browser offers a suggested strong password, the user picks it; the browser fills the fields and saves the password.
   - Do not take screenshots while the user does this.
   - Verify: the user confirms that the fields are filled and that the password is saved in their password manager. Then continue at step 6.
   - If the browser offers nothing:
     - for a password change, continue at step 4;
     - for a new account, or when step 4 is refused, ask the user to generate the password with their password manager, save it there and enter it in the fields themselves. Do not take screenshots while they do this. Verify: the user confirms that the fields are filled and the password is saved. Then continue at step 6.
4. **Fill the new password.** Run this script with the JavaScript tool, with the placeholders replaced:
   ```js
   (() => {
     try {
       const FIELDS = ['<new-password-field>', '<confirm-field>'];
       const LENGTH = 24; // may be lowered only to meet the site's maximum, never below 12
       const SYMBOLS = '!@#$%^&*-_=+'; // remove only characters the site rejects
       const SETS = ['ABCDEFGHJKLMNPQRSTUVWXYZ', 'abcdefghijkmnopqrstuvwxyz', '23456789', SYMBOLS].filter(Boolean);
       const all = document.querySelectorAll('input');
       const found = FIELDS.map((f) => (typeof f === 'number' ? (all[f] ? [all[f]] : []) : Array.from(document.querySelectorAll(f))));
       if (found.some((m) => m.length !== 1)) return { filled: 0, error: 'field-count', counts: found.map((m) => m.length) };
       const els = found.map((m) => m[0]);
       if (new Set(els).size !== els.length) return { filled: 0, error: 'same-field' };
       if (LENGTH < 12 || LENGTH < SETS.length) return { filled: 0, error: 'length-too-short' };
       for (const el of els) {
         if (!(el instanceof HTMLInputElement) || el.type !== 'password') return { filled: 0, error: 'not-password-input' };
         if ((el.autocomplete || '').split(/\s+/).includes('current-password')) return { filled: 0, error: 'current-password-field' };
         if (el.disabled || el.readOnly) return { filled: 0, error: 'not-editable' };
         if (el.maxLength > 0 && el.maxLength < LENGTH) return { filled: 0, error: 'maxlength', maxLength: el.maxLength };
       }
       const ALL = SETS.join('');
       const pick = (chars) => {
         const limit = 256 - (256 % chars.length);
         const b = new Uint8Array(1);
         do { crypto.getRandomValues(b); } while (b[0] >= limit);
         return chars[b[0] % chars.length];
       };
       let pw;
       do { pw = Array.from({ length: LENGTH }, () => pick(ALL)).join(''); }
       while (!SETS.every((set) => [...pw].some((c) => set.includes(c))));
       const setValue = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
       for (const el of els) {
         setValue.call(el, pw);
         el.dispatchEvent(new Event('input', { bubbles: true }));
         el.dispatchEvent(new Event('change', { bubbles: true }));
         el.dispatchEvent(new Event('blur'));
       }
       pw = null;
       return { filled: els.length, expected: FIELDS.length };
     } catch (e) {
       return { filled: -1, error: 'exception' };
     }
   })();
   ```
   Verify: the result has `filled` equal to `expected` and no `error`. On any `error`, stop (R-RUNBOOK-3) and report the result as returned; it never contains the password. Running the script again replaces the value.
   If the platform refuses to run this script (a refusal, not a returned `error`), do not retry, rewrite or split it: continue with the password-manager path in step 3.
5. **Have the user save it.** Ask the user to reveal the new-password field with the site's show-password control, copy the value into their password manager, hide the field again and clear the clipboard.
   - Do not take screenshots or read the page until the user confirms that the password is saved and the field is hidden.
   - Do not submit without that confirmation.
6. **Check the page.** Ask the user to click outside the password fields. Run the structure script again and verify that every chosen field still has `type` `password`. Then read the page with `get_page_text`, or with a screenshot if the layout matters.
   - Never use `read_page`, `find` or console messages (R-BROWSER-8).
   - If the page text shows the password itself, stop and tell the user.
7. **Submit** (approved in the prerequisites). Run this script with the JavaScript tool, with the placeholder replaced:
   ```js
   (() => {
     try {
       const BUTTON = '<submit-button>';
       const all = document.querySelectorAll('button, input[type=submit], input[type=button]');
       const m = typeof BUTTON === 'number' ? (all[BUTTON] ? [all[BUTTON]] : []) : Array.from(document.querySelectorAll(BUTTON));
       if (m.length !== 1) return { clicked: false, error: 'button-count', count: m.length };
       if (m[0].disabled) return { clicked: false, error: 'disabled' };
       m[0].click();
       return { clicked: true };
     } catch (e) {
       return { clicked: false, error: 'exception' };
     }
   })();
   ```
   For a new account, do not use this script: ask the user to click the submit button themselves, so that no script or tool of yours bypasses the platform's own prompt for creating an account (R-BROWSER-5).
   Verify: the result is `clicked: true` (for a new account, the user confirms the click), and `get_page_text` shows success. If the site rejects the password, start again at step 1, because the page may have changed, and include step 2.
8. **Confirm and report.** Ask the user to confirm that the password manager holds the new password. Report the result (R-RUNBOOK-5).

## When a step fails
- **The fields or the submit button cannot be identified uniquely** (no `id` or `name` and no usable index, an empty result, or fields inside an `iframe` or a shadow DOM): stop and report. Never fall back to `read_page` or `find`.
- **The fill script returns an error:** stop and report (R-RUNBOOK-3). Do not use a broader selector such as `input[type=password]`, because it can include the current-password field.
- **The site has no show-password control** (step 5): run the clear script; once `cleared` equals `expected`, continue with the password-manager path in step 3.
- **The site's maximum length is below 12:** stop and ask the user; such a password is weak.
- **The site does not register the value** (for example a submit button stays disabled): stop and report. Do not type the value instead; you do not know it.
- **Before giving up after a fill,** clear the fields so that nothing unknown can be submitted. Use the same placeholders as in step 4:
  ```js
  (() => {
    try {
      const FIELDS = ['<new-password-field>', '<confirm-field>'];
      const all = document.querySelectorAll('input');
      const setValue = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
      let cleared = 0;
      for (const f of FIELDS) {
        const m = typeof f === 'number' ? (all[f] ? [all[f]] : []) : Array.from(document.querySelectorAll(f));
        if (m.length !== 1 || !(m[0] instanceof HTMLInputElement) || !['password', 'text'].includes(m[0].type)) continue;
        setValue.call(m[0], '');
        m[0].dispatchEvent(new Event('input', { bubbles: true }));
        m[0].dispatchEvent(new Event('change', { bubbles: true }));
        cleared++;
      }
      return { cleared, expected: FIELDS.length };
    } catch (e) {
      return { cleared: -1, error: 'exception' };
    }
  })();
  ```
  Verify: `cleared` equals `expected`. If it does not, tell the user and ask them to clear the fields or close the form.
- **The password was submitted but not saved:** the account may be locked out. Tell the user at once, and offer the site's password reset, which the user runs.
