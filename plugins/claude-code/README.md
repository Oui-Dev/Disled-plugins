# Claude Code

The lamp shows what [Claude Code](https://code.claude.com/docs/en/overview)
does. A plugin with events
([docs](https://github.com/Oui-Dev/Disled/blob/main/docs/plugins/events.md)):
Disled runs nothing of it.

| State | Color | When |
|---|---|---|
| Claude is working | red | you send a prompt, tools run, a subagent works |
| Claude waits for your answer | orange, with an alert | Claude asks you a question, a permission or the approval of a plan, or a request fails |
| Claude is done | green | Claude ends its turn, or you interrupt it, and no other session works or waits |

The **Plugins** page of Disled lets you give each state another color.

## Install

You need Disled 4.0 and Claude Code 2.1.335, or later versions of them, on
the same computer.

1. On the **Plugins** page of Disled, install **Claude Code**, under **To
   discover**. Accept what it asks.
2. Its installation note shows one line. Paste it into a session of Claude
   Code, then confirm:

   ```
   /plugin install disled --marketplace https://raw.githubusercontent.com/Oui-Dev/Disled-plugins/main/plugins/claude-code/marketplace.json
   ```

   In the VS Code extension, the line needs Claude Code 2.1.353. In a shell,
   write `claude plugin` in place of `/plugin`.
3. Make the lamp follow **Claude Code** in the popup.

Disled never changes the settings of Claude Code: you paste the line
yourself. It installs the [hooks](https://code.claude.com/docs/en/hooks) of
[`.claude-plugin/plugin.json`](.claude-plugin/plugin.json) with the script that
they run, and nothing else.

**You pasted a block of hooks before?** The versions 1 and 2 of this plugin
asked for it. Remove from `~/.claude/settings.json` the hooks whose address
holds `127.0.0.1:47831`. While Disled runs with this plugin, they do
nothing; while it is closed, Claude Code reports each of them as failed.

**To get the later versions of the hooks by themselves**, run `/plugin` in
Claude Code, open the **Marketplaces** tab, select **disled** and turn
auto-update on: Claude Code leaves it off for the marketplaces that are not
its own. **To remove them**, uninstall **disled** in the **Installed** tab.

## How it works

At each of these events, Claude Code runs [`event.sh`](event.sh) in the
background, which calls Disled on `127.0.0.1` with `curl` and fails without a
word when Disled is closed:

| Event | State |
|---|---|
| `UserPromptSubmit`, `PostToolBatch`, `ElicitationResult` | working |
| `PermissionRequest`, `Elicitation`, `StopFailure` | waiting, with an alert |
| `SubagentStop` | the subagent leaves |
| `Stop`, `Interrupt`, `SessionEnd` | the session leaves, with its subagents |

The script sends the session and the subagent of an event, and nothing else of
it: neither your prompts nor what the tools read. Each session and each
subagent has its own state, and the lamp shows the most urgent one: waiting,
then working, and done when none is left. The lamp thus stays orange while a
question waits, whatever the other subagents do. A command that Claude left in
the background, such as a dev server, does not count as work.

The end of a turn takes the subagents away too, since Claude Code does not
tell of the end of each: not when you interrupt it, nor for the subagent
that reads web pages. **A subagent that still works in the background thus
shows green at the end of the turn, then red again as soon as its next tools
end.**

## What it needs

- **`curl`**, which comes with macOS and with Windows 10 and later. Some
  Linux systems lack it.
- **On Windows, [Git for Windows](https://git-scm.com/downloads/win)**, whose
  shell runs the hooks. Claude Code also needs Git to install from this
  repository.
- **The same system as Disled.** The events go to `127.0.0.1`, so a session
  over SSH, in a container or in the cloud does not reach Disled. In WSL 2,
  set `networkingMode=mirrored` under `[wsl2]` in `.wslconfig`, with
  Windows 11 22H2 or later
  ([docs](https://github.com/Oui-Dev/Disled/blob/main/docs/plugins/events.md#from-wsl-ssh-or-a-container)).

There is nothing to set for a proxy, since `curl` leaves it aside for these
events, nor for the Bash sandbox of Claude Code, which its hooks run
outside of.

## Limits

- No event says that you granted a permission: the lamp stays orange until
  the tools you allowed end.
- When a turn ends while a subagent in the background waits for your answer,
  the lamp turns green although the question still waits.
- When a command of the Bash sandbox asks for a network address, Claude Code
  sends no event: the lamp stays red while the question waits.
- A session that ends without a word, as when its terminal is killed, keeps
  its state for 30 minutes, or 4 hours while it waited for you.
