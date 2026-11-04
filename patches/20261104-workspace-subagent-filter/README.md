# 20261104-workspace-subagent-filter

Hide Superagent executor workspaces from the DSH workspace sidebar and add a
**筛选子代理** filter.

## Target

`@deepseek-ai/dsh-client-ui-workspace@0.2.1-rc.5` — `lib/client.js` (built bundle).

## Apply

From the repository root:

```sh
./scripts/apply.sh ~/.dsh/profiles/web
```

Or manually:

```sh
cd <profile>/node_modules/@deepseek-ai/dsh-client-ui-workspace
cp -a lib/client.js lib/client.js.bak-$(date +%Y%m%d-%H%M%S)
patch -p1 < /path/to/patch.diff
```

Refresh the page. If the menu does not change, restart `dsh-web`.

## Rollback

```sh
./scripts/rollback.sh ~/.dsh/profiles/web
```

## Behavior

| Menu option | Result |
|---|---|
| 隐藏子代理 (default) | executor workspaces hidden |
| 全部对话（显示子代理） | all workspaces shown |
| 仅显示子代理 | only executor workspaces shown |

Detection: workspace path / session cwd matches
`/.dsh/state/superagent[-<profile>]/work/`.

## Limitations

- Search-result rows are not filtered.
- Bundle patch; upgrading the package overwrites it.
- Path-based detection; update the regex if the state layout changes.
