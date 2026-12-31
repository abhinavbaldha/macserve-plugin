---
name: setup
description: Set up MacServe on a Mac, or fix a MacServe server that is offline. Use when the user wants to use a Mac, spare Mac or Mac mini as a server and MacServe isn't set up yet, or when the MacServe tools show no Mac or an offline one.
---

# Set up a Mac with MacServe

MacServe is a Mac app that runs a Linux server on the Mac and gives the projects on it public HTTPS addresses. If it's new to the user, say that in a sentence. Also say that it needs an account, and that it's free to try for 7 days or 1 GB of traffic. After that it needs a paid plan, see https://macserve.io/pricing.

The user does the steps that need their Mac or their account. Guide them one step at a time. Until they have signed in to macserve in step 3, the MacServe tools don't work, so ask them what they see. After that, check with `macserve_get_setup_status`.

## Requirements

An Apple chip (M1 or newer), macOS 13 or later, at least 8 GB of memory and 10 GB of free space. If the user is on that Mac and you can run commands there, check it yourself.

First make sure which Mac will be the server. It may not be the computer you're running on.

## Steps

1. **Install the app.** The user downloads MacServe from https://macserve.io/download, moves it to Applications and opens it. If macOS blocks it the first time, https://macserve.io/docs/getting-started shows what to do. Don't turn off security settings for it.
2. **Create the server.** In the app they choose **Create My Server**. A browser page opens where they create an account or sign in, compare the code and approve the Mac. The app gets Linux ready meanwhile.
3. **Give Claude access.** They sign in to macserve here: in Claude Code with `/mcp`, in other Claude apps under Connectors. The page asks which Macs Claude can access and what it can do.
   If Claude was signed in before the Mac was added, they open https://macserve.io/console/ai-access, choose **Change** next to Claude, select the new Mac and save.
4. **Check.** Call `macserve_get_setup_status`. When it says online, the Mac is a server. Tell the user it has to stay awake, plugged in and online for the projects to be reachable. https://macserve.io/guides/keep-a-mac-online-as-a-server shows the sleep settings. Then offer to deploy a project with the `deploy` skill.

Ask only for what's missing. If the app is already installed or the Mac is already listed, start from there. Never ask for passwords or codes in the chat.

## Troubleshooting

- **No Mac listed:** the Mac isn't connected yet, or Claude isn't allowed to use it. Check step 3 before anyone installs anything again.
- **Offline:** the Mac is asleep, has no internet, or the app is closed. Ask the user to wake it and open MacServe. You can't wake it from here.
- **Paused:** ask whether they want it back online, then call `macserve_control_mac` with the action `connect`.
- **A permission is missing:** the answer names it. The user can allow it under **Change** on the same page. Don't look for a way around it.

If nothing changes for two minutes, stop checking and tell the user what the tool says is wrong. Reinstalling rarely helps.
