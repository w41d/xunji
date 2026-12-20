package com.xunji.app;

import android.content.SharedPreferences;
import android.os.Build;
import android.os.Bundle;

import androidx.annotation.NonNull;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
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
                                result.success(readRecords());
                                break;
                            case "saveRecords":
                                writeRecords(call.argument("data"));
                                result.success(true);
                                break;
                            case "loadPrefs":
                                result.success(readPrefs());
                                break;
                            case "savePrefs":
                                writePrefs(call.argument("prefs"));
                                result.success(true);
                                break;
                            default:
                                result.notImplemented();
                                break;
                        }
                    }
                });
    }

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

    private File recordsFile() {
        return new File(getFilesDir(), "trainlog.json");
    }

    private String readRecords() {
        File f = recordsFile();
        if (!f.exists()) {
            return null;
        }
        try {
            FileInputStream in = new FileInputStream(f);
            ByteArrayOutputStream bos = new ByteArrayOutputStream();
            byte[] buf = new byte[4096];
            int n;
            while ((n = in.read(buf)) > 0) {
                bos.write(buf, 0, n);
            }
            in.close();
            return new String(bos.toByteArray(), "UTF-8");
        } catch (Throwable t) {
            return null;
        }
    }

    private void writeRecords(String data) {
        if (data == null) {
            return;
        }
        try {
            FileOutputStream out = new FileOutputStream(recordsFile());
            out.write(data.getBytes("UTF-8"));
            out.close();
        } catch (Throwable t) {
            // ignore
        }
    }

    private Map<String, Object> readPrefs() {
        SharedPreferences sp = getSharedPreferences("ui_settings", MODE_PRIVATE);
        Map<String, Object> map = new HashMap<>();
        map.put("mode", sp.getInt("mode", 2));
        map.put("style", sp.getInt("style", 0));
        map.put("ui_style", sp.getInt("ui_style", 0));
        map.put("monet", sp.getBoolean("monet", false));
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
        if (mode instanceof Number) ed.putInt("mode", ((Number) mode).intValue());
        if (style instanceof Number) ed.putInt("style", ((Number) style).intValue());
        if (uiStyle instanceof Number) ed.putInt("ui_style", ((Number) uiStyle).intValue());
        if (monet instanceof Boolean) ed.putBoolean("monet", (Boolean) monet);
        ed.apply();
    }
}
