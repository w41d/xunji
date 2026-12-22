package com.xunji.app;

import android.app.Activity;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;

import androidx.annotation.NonNull;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {

    private static final String CHANNEL = "com.xunji.app/native";
    private static final String RECORDS_NAME = "trainlog.json";
    private static final String BACKUP_NAME = "trainlog.json.bak";
    private static final String CORRUPT_NAME = "trainlog.json.bad";
    private static final int REQ_EXPORT = 4001;
    private static final int REQ_IMPORT = 4002;
    private static final int MAX_IMPORT_BYTES = 8 * 1024 * 1024;

    private MethodChannel.Result pendingResult;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
                .setMethodCallHandler(new MethodChannel.MethodCallHandler() {
                    @Override
                    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
                        switch (call.method) {
                            case "getPalettes":
                                result.success(readPalettes());
                                break;
                            case "loadRecords":
                                result.success(readRecordsWithFallback());
                                break;
                            case "saveRecords":
                                result.success(writeRecords(call.argument("data")));
                                break;
                            case "recoverCorrupt":
                                result.success(recoverCorrupt());
                                break;
                            case "loadPrefs":
                                result.success(readPrefs());
                                break;
                            case "savePrefs":
                                writePrefs(call.argument("prefs"));
                                result.success(true);
                                break;
                            case "exportBackup":
                                startExport(result);
                                break;
                            case "importBackup":
                                startImport(result);
                                break;
                            case "getVersion":
                                result.success(readVersion());
                                break;
                            case "openUrl":
                                result.success(openUrl(call.argument("url")));
                                break;
                            default:
                                result.notImplemented();
                                break;
                        }
                    }
                });
    }

    // ------------------------------------------------------------ palettes

    private List<List<Integer>> readPalettes() {
        List<List<Integer>> out = new ArrayList<>();
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return out;
        }
        int[][] ids = new int[][]{
                new int[]{
                        android.R.color.system_accent1_0, android.R.color.system_accent1_10,
                        android.R.color.system_accent1_50, android.R.color.system_accent1_100,
                        android.R.color.system_accent1_200, android.R.color.system_accent1_300,
                        android.R.color.system_accent1_400, android.R.color.system_accent1_500,
                        android.R.color.system_accent1_600, android.R.color.system_accent1_700,
                        android.R.color.system_accent1_800, android.R.color.system_accent1_900,
                        android.R.color.system_accent1_1000
                },
                new int[]{
                        android.R.color.system_accent2_0, android.R.color.system_accent2_10,
                        android.R.color.system_accent2_50, android.R.color.system_accent2_100,
                        android.R.color.system_accent2_200, android.R.color.system_accent2_300,
                        android.R.color.system_accent2_400, android.R.color.system_accent2_500,
                        android.R.color.system_accent2_600, android.R.color.system_accent2_700,
                        android.R.color.system_accent2_800, android.R.color.system_accent2_900,
                        android.R.color.system_accent2_1000
                },
                new int[]{
                        android.R.color.system_accent3_0, android.R.color.system_accent3_10,
                        android.R.color.system_accent3_50, android.R.color.system_accent3_100,
                        android.R.color.system_accent3_200, android.R.color.system_accent3_300,
                        android.R.color.system_accent3_400, android.R.color.system_accent3_500,
                        android.R.color.system_accent3_600, android.R.color.system_accent3_700,
                        android.R.color.system_accent3_800, android.R.color.system_accent3_900,
                        android.R.color.system_accent3_1000
                },
                new int[]{
                        android.R.color.system_neutral1_0, android.R.color.system_neutral1_10,
                        android.R.color.system_neutral1_50, android.R.color.system_neutral1_100,
                        android.R.color.system_neutral1_200, android.R.color.system_neutral1_300,
                        android.R.color.system_neutral1_400, android.R.color.system_neutral1_500,
                        android.R.color.system_neutral1_600, android.R.color.system_neutral1_700,
                        android.R.color.system_neutral1_800, android.R.color.system_neutral1_900,
                        android.R.color.system_neutral1_1000
                },
                new int[]{
                        android.R.color.system_neutral2_0, android.R.color.system_neutral2_10,
                        android.R.color.system_neutral2_50, android.R.color.system_neutral2_100,
                        android.R.color.system_neutral2_200, android.R.color.system_neutral2_300,
                        android.R.color.system_neutral2_400, android.R.color.system_neutral2_500,
                        android.R.color.system_neutral2_600, android.R.color.system_neutral2_700,
                        android.R.color.system_neutral2_800, android.R.color.system_neutral2_900,
                        android.R.color.system_neutral2_1000
                }
        };
        for (int[] group : ids) {
            List<Integer> tones = new ArrayList<>();
            for (int id : group) {
                int color;
                try {
                    color = getResources().getColor(id, getTheme());
                } catch (Throwable t) {
                    color = 0xFF808080;
                }
                tones.add(color);
            }
            out.add(tones);
        }
        return out;
    }

    // ------------------------------------------------------------ records

    private File recordsFile() {
        return new File(getFilesDir(), RECORDS_NAME);
    }

    private File backupFile() {
        return new File(getFilesDir(), BACKUP_NAME);
    }

    private File corruptFile() {
        return new File(getFilesDir(), CORRUPT_NAME);
    }

    private String readFile(File f) {
        if (f == null || !f.exists()) {
            return null;
        }
        try (FileInputStream in = new FileInputStream(f)) {
            ByteArrayOutputStream bos = new ByteArrayOutputStream();
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) {
                bos.write(buf, 0, n);
            }
            return new String(bos.toByteArray(), StandardCharsets.UTF_8);
        } catch (Throwable t) {
            return null;
        }
    }

    private String readRecordsWithFallback() {
        String main = readFile(recordsFile());
        if (main != null && !main.trim().isEmpty()) {
            return main;
        }
        return readFile(backupFile());
    }

    /**
     * 原子写入：先写 .tmp 并落盘，再把旧文件挪成 .bak，最后 rename 成正式文件。
     * 任一步失败都不会破坏原来的 trainlog.json。
     */
    private boolean writeRecords(Object data) {
        if (!(data instanceof String)) {
            return false;
        }
        File tmp = new File(getFilesDir(), RECORDS_NAME + ".tmp");
        try {
            byte[] bytes = ((String) data).getBytes(StandardCharsets.UTF_8);
            try (FileOutputStream out = new FileOutputStream(tmp)) {
                out.write(bytes);
                out.flush();
                out.getFD().sync();
            }
            File main = recordsFile();
            File bak = backupFile();
            if (main.exists()) {
                if (bak.exists() && !bak.delete()) {
                    // 旧的 .bak 删不掉不影响继续，rename 会覆盖
                }
                if (!main.renameTo(bak)) {
                    // 备份失败时复制一份兜底
                    String old = readFile(main);
                    if (old != null) {
                        try (FileOutputStream bo = new FileOutputStream(bak)) {
                            bo.write(old.getBytes(StandardCharsets.UTF_8));
                        } catch (Throwable ignored) {
                        }
                    }
                    if (!main.delete()) {
                        tmp.delete();
                        return false;
                    }
                }
            }
            if (!tmp.renameTo(main)) {
                tmp.delete();
                return false;
            }
            return true;
        } catch (Throwable t) {
            try {
                tmp.delete();
            } catch (Throwable ignored) {
            }
            return false;
        }
    }

    /**
     * 主文件解析失败时由 Dart 调用：把坏文件改名为 trainlog.json.bad 留证，
     * 若存在 .bak 则恢复为正式文件并返回其内容。
     */
    private Map<String, Object> recoverCorrupt() {
        Map<String, Object> out = new HashMap<>();
        File main = recordsFile();
        File bak = backupFile();
        File bad = corruptFile();
        boolean quarantined = false;
        try {
            if (main.exists()) {
                if (bad.exists()) {
                    bad.delete();
                }
                quarantined = main.renameTo(bad);
            }
        } catch (Throwable ignored) {
        }
        String recovered = null;
        try {
            if (bak.exists()) {
                if (main.exists()) {
                    main.delete();
                }
                if (bak.renameTo(main)) {
                    recovered = readFile(main);
                }
            }
        } catch (Throwable ignored) {
        }
        out.put("quarantined", quarantined);
        out.put("recovered", recovered);
        return out;
    }

    // ------------------------------------------------------------ prefs

    private Map<String, Object> readPrefs() {
        SharedPreferences sp = getSharedPreferences("ui_settings", MODE_PRIVATE);
        Map<String, Object> map = new HashMap<>();
        map.put("mode", sp.getInt("mode", 2));
        map.put("style", sp.getInt("style", 0));
        map.put("ui_style", sp.getInt("ui_style", 0));
        map.put("monet", sp.getBoolean("monet", false));
        map.put("quick_actions", sp.getString("quick_actions", ""));
        return map;
    }

    private void writePrefs(Map<String, Object> prefs) {
        if (prefs == null) {
            return;
        }
        SharedPreferences.Editor ed = getSharedPreferences("ui_settings", MODE_PRIVATE).edit();
        Object mode = prefs.get("mode");
        Object style = prefs.get("style");
        Object uiStyle = prefs.get("ui_style");
        Object monet = prefs.get("monet");
        Object quickActions = prefs.get("quick_actions");
        if (mode instanceof Number) ed.putInt("mode", ((Number) mode).intValue());
        if (style instanceof Number) ed.putInt("style", ((Number) style).intValue());
        if (uiStyle instanceof Number) ed.putInt("ui_style", ((Number) uiStyle).intValue());
        if (monet instanceof Boolean) ed.putBoolean("monet", (Boolean) monet);
        if (quickActions instanceof String) ed.putString("quick_actions", (String) quickActions);
        ed.apply();
    }

    // ------------------------------------------------------------ backup export / import (SAF)

    private void startExport(MethodChannel.Result result) {
        if (pendingResult != null) {
            result.error("busy", "已有文件操作在进行中", null);
            return;
        }
        try {
            Intent intent = new Intent(Intent.ACTION_CREATE_DOCUMENT);
            intent.addCategory(Intent.CATEGORY_OPENABLE);
            intent.setType("application/json");
            intent.putExtra(Intent.EXTRA_TITLE, "xunji-backup-" + new java.text.SimpleDateFormat("yyyyMMdd-HHmm", java.util.Locale.US).format(new java.util.Date()) + ".json");
            pendingResult = result;
            startActivityForResult(intent, REQ_EXPORT);
        } catch (Throwable t) {
            pendingResult = null;
            result.success(null);
        }
    }

    private void startImport(MethodChannel.Result result) {
        if (pendingResult != null) {
            result.error("busy", "已有文件操作在进行中", null);
            return;
        }
        try {
            Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
            intent.addCategory(Intent.CATEGORY_OPENABLE);
            intent.setType("*/*");
            intent.putExtra(Intent.EXTRA_MIME_TYPES, new String[]{"application/json", "text/plain", "application/octet-stream"});
            pendingResult = result;
            startActivityForResult(intent, REQ_IMPORT);
        } catch (Throwable t) {
            pendingResult = null;
            result.success(null);
        }
    }

    @Override
    public void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode != REQ_EXPORT && requestCode != REQ_IMPORT) {
            return;
        }
        if (resultCode != Activity.RESULT_OK || data == null || data.getData() == null) {
            if (pendingResult != null) {
                pendingResult.success(null);
                pendingResult = null;
            }
            return;
        }
        Uri uri = data.getData();
        if (requestCode == REQ_EXPORT) {
            String content = readRecordsWithFallback();
            boolean ok = false;
            if (content != null) {
                try (OutputStream out = getContentResolver().openOutputStream(uri, "wt")) {
                    if (out != null) {
                        out.write(content.getBytes(StandardCharsets.UTF_8));
                        out.flush();
                        ok = true;
                    }
                } catch (Throwable ignored) {
                }
            }
            if (pendingResult != null) {
                pendingResult.success(ok);
                pendingResult = null;
            }
        } else {
            String text = null;
            try (InputStream in = getContentResolver().openInputStream(uri)) {
                if (in != null) {
                    ByteArrayOutputStream bos = new ByteArrayOutputStream();
                    byte[] buf = new byte[8192];
                    int n;
                    while ((n = in.read(buf)) > 0) {
                        bos.write(buf, 0, n);
                        if (bos.size() > MAX_IMPORT_BYTES) {
                            bos = null;
                            break;
                        }
                    }
                    if (bos != null) {
                        text = new String(bos.toByteArray(), StandardCharsets.UTF_8);
                    }
                }
            } catch (Throwable ignored) {
            }
            if (pendingResult != null) {
                pendingResult.success(text);
                pendingResult = null;
            }
        }
    }

    // ------------------------------------------------------------ misc

    private String readVersion() {
        try {
            return getPackageManager().getPackageInfo(getPackageName(), 0).versionName;
        } catch (Throwable t) {
            return "";
        }
    }

    private boolean openUrl(Object url) {
        if (!(url instanceof String)) {
            return false;
        }
        try {
            Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse((String) url));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(intent);
            return true;
        } catch (Throwable t) {
            return false;
        }
    }
}
