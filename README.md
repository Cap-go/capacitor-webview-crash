# @capgo/capacitor-webview-crash

Keep your Capacitor app alive when the WebView crashes: detect recovered crashes, restart dead WebViews natively, and recycle long-running WebViews before they run out of memory.

<a href="https://capgo.app/?ref=plugin_webview_crash">
  <img
    src="https://capgo.app/readme-banner.svg?repo=Cap-go/capacitor-webview-crash"
    alt="Capgo - Build Capacitor apps with AI, ship updates instantly"
  />
</a>

<div align="center">
  <p>
    <b>Capgo</b>: push fixes to your Capacitor users in minutes, build signed iOS and Android apps without a Mac, and
    roll back in one click.
  </p>
  <h2>
    <a href="https://capgo.app/register/?ref=plugin_webview_crash">➡️ Get started for free</a>
  </h2>
  <p>14-day unlimited free trial. No credit card required</p>
</div>

> 🤖 **Building with an AI coding agent?** Install [Capgo skills](https://capgo.app/skills/?ref=plugin_webview_crash) so Claude Code, Codex, Cursor, Copilot, or Gemini CLI know how to install and use `@capgo/capacitor-webview-crash` in your Capacitor app: `npx skills add Cap-go/capgo-skills`. Then ask your agent: _"Add @capgo/capacitor-webview-crash to my Capacitor app and wire it up."_ [Agent setup guides](https://capgo.app/agents/?ref=plugin_webview_crash) · [Hosted MCP](https://capgo.app/docs/ai/mcp/?ref=plugin_webview_crash)

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Cap-go/capacitor-webview-crash/main/assets/github-social-preview.png"
    alt="@capgo/capacitor-webview-crash for Capacitor apps"
    width="300"
  />
</p>

## Built and maintained with AI

We build, improve and fix our plugins with heavy use of AI, so issues usually get fixed in under a day and pull requests get feedback the same day. A human still reviews, tests and merges 50+ pull requests daily.

- Most plugin issues get a fix pull request the same day, often within a couple of hours, and are usually resolved in one to two days.
- Every pull request goes through our AI review system, usually within minutes.
- Our AI pre-checks tests, code review, conventions and security, then a human reviews, tests and merges.
- A human, Martin, reviews, tests and merges 50+ pull requests every day.
- In the last 90 days, 95% of plugin issues were resolved.

[Learn more about how we build with AI](https://capgo.app/docs/plugins/ai-engineering/)

## Key features

- **Crash recovery**: `restartOnCrash` restarts the WebView when its renderer process dies.
- **Recovery info**: `getPendingCrashInfo()` and `clearPendingCrashInfo()`, plus the `webViewRestoredAfterCrash` event.
- **Scheduled recycling**: `restartIntervalMs` or `restartCron` replaces long-running WebViews.
- **Manual restart**: `restartWebView()` creates a fresh WebView.
- **Testing**: `simulateCrashRecovery()` exercises your recovery flow.
- **Platforms**: iOS and Android. Web only supports the testing helpers.

## What It Does

- Stores a native crash marker when Android reports `onRenderProcessGone`.
- Hooks the iOS WebView termination callback and persists equivalent crash metadata.
- Restarts the WebView natively after crashes so recovery does not depend on a still-running JavaScript runtime.
- Can restart the WebView on a fixed native interval for kiosk, POS, signage, telemetry, and other always-on apps.
- Lets JavaScript request a native WebView restart with `restartWebView()` when the app wants to proactively recycle memory.
- Exposes the marker through an event, a polling method, and a simulation helper for testing recovery flows.
- Ships a web implementation that simulates the same recovery flow with local storage.

## What It Does Not Do

- Prevent the underlying WebView crash from happening.
- Restore lost in-memory JavaScript state automatically.
- Replace application-level state persistence. Persist critical state before enabling scheduled restarts.

## Compatibility

| Plugin version | Capacitor compatibility | Maintained |
| -------------- | ----------------------- | ---------- |
| v9.\*.\*       | v9.\*.\*                | ✅         |
| v8.\*.\*       | v8.\*.\*                | On demand  |
| v7.\*.\*       | v7.\*.\*                | On demand  |
| v6.\*.\*       | v6.\*.\*                | On demand  |

Policy:

- New plugins start at version `9.0.0` (Capacitor 9 baseline).
- Backward compatibility for older Capacitor majors is supported on demand.

## Migrating from v8 to v9

v9 of `@capgo/capacitor-webview-crash` targets Capacitor 9. Update Capacitor and this plugin together, then sync the native projects:

```bash
npm install @capacitor/core@^9.0.0 @capacitor/cli@^9.0.0 @capacitor/ios@^9.0.0 @capacitor/android@^9.0.0 @capgo/capacitor-webview-crash@^9.0.0
npx cap sync
```

Capacitor 9 needs Node.js 24+, iOS 16+ (Xcode 27) and Android minSdk 26 / compileSdk 37. Follow the official [Capacitor 9 update guide](https://capacitorjs.com/docs/updating/9-0) for the app side changes.

No plugin API was removed: the JavaScript API of v9 is the same as v8.

## Install

You can use our AI-Assisted Setup to install the plugin. Add the Capgo skills to your AI tool using the following command:

```bash
npx skills add https://github.com/cap-go/capacitor-skills --skill capacitor-plugins
```

Then use the following prompt:

```text
Use the `capacitor-plugins` skill from `cap-go/capacitor-skills` to install the `@capgo/capacitor-webview-crash` plugin in my project.
```

If you prefer Manual Setup, install the plugin by running the following commands and follow the platform-specific instructions below:

```bash
npm install @capgo/capacitor-webview-crash
npx cap sync
```

## Usage

```typescript
import { WebViewCrash } from '@capgo/capacitor-webview-crash';

await WebViewCrash.addListener('webViewRestoredAfterCrash', async (info) => {
  console.log('Recovered after a WebView crash', info);
  await WebViewCrash.clearPendingCrashInfo();
});

await WebViewCrash.addListener('webViewRestoredAfterRestart', async (info) => {
  console.log('Recovered after a native WebView restart', info);
  await WebViewCrash.clearPendingCrashInfo();
});

const pending = await WebViewCrash.getPendingCrashInfo();
if (pending.value) {
  console.log('Pending crash or restart marker', pending.value);
}
```

Use `simulateCrashRecovery()` in development or automated tests to exercise your recovery UI without forcing a real native WebView crash.

Call `restartWebView()` when the current JavaScript runtime decides the native WebView should be replaced:

```typescript
await WebViewCrash.restartWebView();
```

The call writes a pending marker with `reason: 'manualRestart'`, then native code restarts the WebView. Android recreates the host Activity. iOS rebuilds the Capacitor bridge view so a new `WKWebView` is created instead of reloading the current page.

## Native Auto Restart

Configure the plugin in `capacitor.config.ts` so restart decisions happen in native code, even when the JavaScript runtime is unavailable:

```typescript
import type { CapacitorConfig } from '@capacitor/cli';
import type { WebViewCrashPluginConfig } from '@capgo/capacitor-webview-crash';

const webViewCrash: WebViewCrashPluginConfig = {
  // Keep native crash recovery enabled. This is the default.
  restartOnCrash: true,

  // Use a 5-field cron schedule in the device local timezone.
  // Do not combine restartCron with an active restartIntervalMs.
  restartCron: '0 3 * * *',

  // Optional delay before restarting after a crash.
  restartAfterCrashDelayMs: 0,
};

const config: CapacitorConfig = {
  plugins: {
    WebViewCrash: webViewCrash,
  },
};

export default config;
```

Use scheduled restarts for apps that stay open for days: kiosk screens, control-room dashboards, point-of-sale terminals, warehouse scanners, vehicle tablets, or any Capacitor app that cannot rely on users force-closing it. The restart is native, writes a pending marker with `reason: 'periodicRestart'`, and then creates a fresh WebView.

Set `restartIntervalMs` to a maintenance window that your product can tolerate, or set `restartCron` for a wall-clock schedule such as `0 3 * * *` for a daily 03:00 restart. `restartCron` uses 5-field cron syntax in the device local timezone and supports `*`, lists, ranges, and steps. Do not configure both schedules at once: native initialization throws a fatal config error when `restartCron` is set and `restartIntervalMs` is greater than `0`. The user will get a fresh JavaScript runtime, so persist unsaved form state, queued events, and in-progress work before enabling a short interval or cron schedule.

## Config Type

```typescript
export interface WebViewCrashPluginConfig {
  restartOnCrash?: boolean;
  restartIntervalMs?: number;
  restartCron?: string;
  restartAfterCrashDelayMs?: number;
}
```

## Platform Notes

- **iOS:** Uses method swizzling on Capacitor's `WebViewDelegationHandler` to persist crash metadata before Capacitor reloads the WebView. Manual and scheduled restarts rebuild the Capacitor bridge view so a new `WKWebView` instance is created. No extra permissions are required.
- **Android:** Registers a Capacitor `WebViewListener` and persists crash metadata from `onRenderProcessGone`. Crash and scheduled restarts reset the bridge and recreate the host activity, giving the app a fresh WebView. No extra permissions are required.
- **Web:** There is no real browser crash detection. The web implementation only simulates the recovery flow with local storage.

## Documentation

- [Plugin docs](https://capgo.app/docs/plugins/webview-crash/)
- [Getting started guide](https://capgo.app/docs/plugins/webview-crash/getting-started/)
- [Example app](./example-app)

<!-- capgo-related-plugins:start -->
## Related Capgo Plugins

### Related & complementary Capgo plugins

- [`@capgo/capacitor-webview-guardian`](https://github.com/Cap-go/capacitor-webview-guardian) ([docs](https://capgo.app/docs/plugins/webview-guardian/)) — Detects silent OS background WebView termination on foreground resume via heartbeat probes and automatically relaunches the WebView. Handles silent OS background kills; pair with `capacitor-webview-crash` for active render crashes.
- [`@capgo/capacitor-webview-version-checker`](https://github.com/Cap-go/capacitor-webview-version-checker) ([docs](https://capgo.app/docs/plugins/webview-version-checker/)) — Checks Android System WebView version against minimum requirements and presents native update prompts to Google Play. Prevents compatibility crashes from old Android WebViews before they happen.

<!-- capgo-related-plugins:end -->

## API

<docgen-index>

- [`getPendingCrashInfo()`](#getpendingcrashinfo)
- [`clearPendingCrashInfo()`](#clearpendingcrashinfo)
- [`simulateCrashRecovery()`](#simulatecrashrecovery)
- [`restartWebView()`](#restartwebview)
- [`addListener('webViewRestoredAfterCrash' | 'webViewRestoredAfterRestart', ...)`](#addlistenerwebviewrestoredaftercrash--webviewrestoredafterrestart-)
- [`removeAllListeners()`](#removealllisteners)
- [`getPluginVersion()`](#getpluginversion)
- [Interfaces](#interfaces)
- [Type Aliases](#type-aliases)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

Capacitor API for recovered WebView crash and restart detection.

### getPendingCrashInfo()

```typescript
getPendingCrashInfo() => Promise<PendingCrashInfoResult>
```

Returns the pending native crash or restart marker, if one exists.

**Returns:** <code>Promise&lt;<a href="#pendingcrashinforesult">PendingCrashInfoResult</a>&gt;</code>

---

### clearPendingCrashInfo()

```typescript
clearPendingCrashInfo() => Promise<void>
```

Clears the stored marker after the app has handled recovery.

---

### simulateCrashRecovery()

```typescript
simulateCrashRecovery() => Promise<PendingCrashInfoResult>
```

Creates a fake crash marker so recovery flows can be tested locally.

**Returns:** <code>Promise&lt;<a href="#pendingcrashinforesult">PendingCrashInfoResult</a>&gt;</code>

---

### restartWebView()

```typescript
restartWebView() => Promise<PendingCrashInfoResult>
```

Stores a manual restart marker and asks native code to create a fresh WebView.

On Android this recreates the host Activity. On iOS this rebuilds the Capacitor bridge view so a new `WKWebView`
instance is created instead of reloading the current page.

**Returns:** <code>Promise&lt;<a href="#pendingcrashinforesult">PendingCrashInfoResult</a>&gt;</code>

---

### addListener('webViewRestoredAfterCrash' | 'webViewRestoredAfterRestart', ...)

```typescript
addListener(eventName: 'webViewRestoredAfterCrash' | 'webViewRestoredAfterRestart', listenerFunc: (info: WebViewCrashInfo) => void) => Promise<PluginListenerHandle>
```

Fires after a new JavaScript runtime attaches a listener and a matching marker is still pending.

| Param              | Type                                                                             |
| ------------------ | -------------------------------------------------------------------------------- |
| **`eventName`**    | <code>'webViewRestoredAfterCrash' \| 'webViewRestoredAfterRestart'</code>        |
| **`listenerFunc`** | <code>(info: <a href="#webviewcrashinfo">WebViewCrashInfo</a>) =&gt; void</code> |

**Returns:** <code>Promise&lt;<a href="#pluginlistenerhandle">PluginListenerHandle</a>&gt;</code>

---

### removeAllListeners()

```typescript
removeAllListeners() => Promise<void>
```

Removes all plugin listeners.

---

### getPluginVersion()

```typescript
getPluginVersion() => Promise<{ version: string; }>
```

Get the native Capacitor plugin version.

On web, resolves with `{ version: 'web' }`.

On a native binary built before this method existed (9.1.0), the call rejects with
code `UNIMPLEMENTED`: treat that as a plugin version older than 9.1.0.
A binary without this plugin also rejects with `UNIMPLEMENTED`, so check
`Capacitor.isPluginAvailable('WebViewCrash')` first: when it returns `false`, the
binary has no plugin version and every WebViewCrash method fails.

**Returns:** <code>Promise&lt;{ version: string; }&gt;</code>

**Since:** 9.1.0

---

### Interfaces

#### PendingCrashInfoResult

Pending crash or restart marker returned to JavaScript.

| Prop        | Type                                                                  | Description                                                            |
| ----------- | --------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| **`value`** | <code><a href="#webviewcrashinfo">WebViewCrashInfo</a> \| null</code> | Stored crash or restart metadata, or `null` when no marker is pending. |

#### WebViewCrashInfo

Metadata captured natively after the previous WebView process died or was restarted.

| Prop                         | Type                                                                  | Description                                                      |
| ---------------------------- | --------------------------------------------------------------------- | ---------------------------------------------------------------- |
| **`platform`**               | <code><a href="#webviewcrashplatform">WebViewCrashPlatform</a></code> | Platform that detected and stored the marker.                    |
| **`timestamp`**              | <code>number</code>                                                   | Unix timestamp in milliseconds for when the marker was written.  |
| **`timestampISO`**           | <code>string</code>                                                   | ISO-8601 version of `timestamp`.                                 |
| **`reason`**                 | <code><a href="#webviewcrashreason">WebViewCrashReason</a></code>     | Platform-specific reason for the crash or restart marker.        |
| **`url`**                    | <code>string</code>                                                   | Last known WebView URL when the marker was written.              |
| **`didCrash`**               | <code>boolean</code>                                                  | Android-only hint from `RenderProcessGoneDetail.didCrash()`.     |
| **`rendererPriorityAtExit`** | <code>number</code>                                                   | Android-only renderer priority reported at exit.                 |
| **`appState`**               | <code><a href="#webviewcrashappstate">WebViewCrashAppState</a></code> | iOS-only application state captured when the marker was written. |

#### PluginListenerHandle

| Prop         | Type                                      |
| ------------ | ----------------------------------------- |
| **`remove`** | <code>() =&gt; Promise&lt;void&gt;</code> |

### Type Aliases

#### WebViewCrashPlatform

Platform that produced the stored marker.

<code>'android' | 'ios' | 'web'</code>

#### WebViewCrashReason

Native reason reported for the previous WebView failure or restart.

<code>'renderProcessGone' | 'webContentProcessDidTerminate' | 'periodicRestart' | 'manualRestart' | 'simulated'</code>

#### WebViewCrashAppState

Best-effort application state captured on iOS when the WebView process died.

<code>'active' | 'inactive' | 'background' | 'unknown'</code>

</docgen-api>
