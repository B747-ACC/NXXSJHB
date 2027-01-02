package com.example.nxxsjhcampushub;

import android.Manifest;
import android.annotation.SuppressLint;
import android.app.Activity;
import android.app.AlarmManager;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.ContentValues;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Color;
import android.media.MediaScannerConnection;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.provider.MediaStore;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.webkit.CookieManager;
import android.webkit.JavascriptInterface;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

import com.tom_roush.pdfbox.android.PDFBoxResourceLoader;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TimeZone;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class MainActivity extends Activity {
    private static final String PORTAL_URL = "https://ehall.njxzc.edu.cn/";
    private static final String XSXK_URL = "http://xsxk.njxzc.edu.cn/xsxk/profile/index.html";
    private static final String LAUNDRY_URL = "https://h5.qiekj.com/#/pages/order/orderList/orderList";

    private static final String[] TAB_LABELS = {
            "日历", "门户", "选课", "洗涤", "官网", "我的"
    };

    private static final String EXAM_API = "https://ehall.njxzc.edu.cn/jwapp/sys/studentWdksapApp";
    private static final String EHAIL_COOKIE_URL = "https://ehall.njxzc.edu.cn/jwapp/";
    private static final int REQ_STORAGE_QR = 3001;

    private final WebView[] webViews = new WebView[TAB_LABELS.length];
    private final TextView[] tabViews = new TextView[TAB_LABELS.length];
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private final StringBuilder consoleLog = new StringBuilder();
    private FrameLayout content;
    private View portalErrorView;
    private boolean portalLoadFailed = false;
    private boolean appasReady = false;
    private String pendingServiceUrl = "";
    private int currentTab = 0;
    private boolean pendingQrSave = false;
    private String laundryFilterScript = "";
    private String portalFitScript = "";
    private String serviceFitScript = "";
    private String jwappFitScript = "";
    private String xsxkInitScript = "";
    private String xsxkPageScript = "";
    private String xsxkRestoreScript = "";
    private static final int REQ_NOTIFICATIONS = 3002;

    private static final String MOBILE_UA =
            "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 "
                    + "(KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36";
    private static final String PORTAL_DESKTOP_UA =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
                    + "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36";
    private static final String APPAS_HOME_URL = "https://appas.appcasb.njxzc.edu.cn/";
    private static final String APPAS_PREFIX = "https://appas.appcasb.njxzc.edu.cn/";
    private static final String APAAS_PREFIX = "https://apaas.njxzc.edu.cn/app/";

    @SuppressLint("SetJavaScriptEnabled")
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        try {
            PDFBoxResourceLoader.init(getApplicationContext());
        } catch (Throwable error) {
            appendLog("[pdf] resource loader init failed: " + error.getMessage());
        }
        getWindow().setStatusBarColor(Color.WHITE);
        getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR);

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU
                && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, REQ_NOTIFICATIONS);
        }
        laundryFilterScript = readAsset("laundry_filter.js");
        portalFitScript = readAsset("portal_fit.js");
        serviceFitScript = readAsset("service_fit.js");
        jwappFitScript = readAsset("jwapp_fit.js");
        xsxkInitScript = readAsset("xsxk_init.js");
        xsxkPageScript = readAsset("xsxk_page.js");
        xsxkRestoreScript = readAsset("xsxk_restore.js");

        FrameLayout root = new FrameLayout(this);
        root.setBackgroundColor(Color.rgb(245, 246, 248));

        LinearLayout column = new LinearLayout(this);
        column.setOrientation(LinearLayout.VERTICAL);
        root.addView(column, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        content = new FrameLayout(this);
        column.addView(content, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        View divider = new View(this);
        divider.setBackgroundColor(Color.rgb(229, 231, 235));
        column.addView(divider, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 1));

        LinearLayout navigation = new LinearLayout(this);
        navigation.setOrientation(LinearLayout.HORIZONTAL);
        navigation.setBackgroundColor(Color.WHITE);
        navigation.setPadding(4, 4, 4, 6);
        column.addView(navigation, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));

        for (int i = 0; i < TAB_LABELS.length; i++) {
            final int index = i;
            TextView tab = new TextView(this);
            tab.setText(TAB_LABELS[i]);
            tab.setGravity(Gravity.CENTER);
            tab.setTextSize(13);
            tab.setPadding(6, 10, 6, 10);
            tab.setOnClickListener(v -> selectTab(index));
            tabViews[i] = tab;
            navigation.addView(tab, new LinearLayout.LayoutParams(
                    0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        }

        for (int i = 0; i < TAB_LABELS.length; i++) {
            WebView view = createWebView(i);
            webViews[i] = view;
            content.addView(view, new FrameLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
            view.setVisibility(i == 0 ? View.VISIBLE : View.GONE);
        }

        portalErrorView = createPortalErrorView();
        portalErrorView.setVisibility(View.GONE);
        content.addView(portalErrorView, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        webViews[0].loadUrl("file:///android_asset/calendar.html");
        webViews[1].loadUrl(PORTAL_URL);
        webViews[2].loadUrl(XSXK_URL);
        webViews[3].loadUrl("file:///android_asset/wash.html");
        webViews[4].loadUrl("file:///android_asset/official.html");
        webViews[5].loadUrl("file:///android_asset/my.html");

        setContentView(root);
        selectTab(0);
    }

    @SuppressLint("SetJavaScriptEnabled")
    private WebView createWebView(int index) {
        WebView view = new WebView(this);
        view.setBackgroundColor(Color.WHITE);
        WebSettings settings = view.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setDatabaseEnabled(true);
        settings.setAllowFileAccess(true);
        settings.setAllowContentAccess(true);
        settings.setAllowFileAccessFromFileURLs(true);
        settings.setAllowUniversalAccessFromFileURLs(true);
        settings.setLoadWithOverviewMode(true);
        settings.setUseWideViewPort(true);
        settings.setMixedContentMode(WebSettings.MIXED_CONTENT_ALWAYS_ALLOW);
        settings.setUserAgentString(index == 1 ? PORTAL_DESKTOP_UA : MOBILE_UA);

        CookieManager cookies = CookieManager.getInstance();
        cookies.setAcceptCookie(true);
        cookies.setAcceptThirdPartyCookies(view, true);

        if (index == 0 || index == 3 || index == 4 || index == 5) {
            view.addJavascriptInterface(new AndroidBridge(), "native");
        }
        if (index == 2) {
            view.addJavascriptInterface(new XsxkBridge(), "campusXsxk");
        }
        if (index == 3) {
            view.addJavascriptInterface(new LaundryBridge(), "campusLaundry");
        }
        view.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView webView,
                                                    WebResourceRequest request) {
                if (index != 1 || request == null || !request.isForMainFrame()) {
                    return false;
                }
                String requestUrl = request.getUrl().toString();
                String mappedUrl = mapApaasToAppas(requestUrl);
                String targetUrl = upgradeInsecureEhallUrl(
                        mappedUrl.isEmpty() ? requestUrl : mappedUrl);
                if (!appasReady && pendingServiceUrl.isEmpty()
                        && isAppasTargetUrl(targetUrl)) {
                    pendingServiceUrl = targetUrl;
                    webView.loadUrl(APPAS_HOME_URL);
                    return true;
                }
                if (!mappedUrl.isEmpty() || !targetUrl.equals(requestUrl)) {
                    webView.loadUrl(targetUrl);
                    return true;
                }
                return false;
            }

            @Override
            public void onPageStarted(WebView webView, String url,
                                      android.graphics.Bitmap favicon) {
                super.onPageStarted(webView, url, favicon);
                if (index == 1) {
                    if (portalLoadFailed) {
                        portalLoadFailed = false;
                        if (portalErrorView != null) {
                            portalErrorView.setVisibility(View.GONE);
                        }
                    }
                    if (url != null) {
                        if (url.contains("authserver.njxzc.edu.cn")) {
                            appasReady = false;
                        }
                        String wanted = url.contains("authserver.njxzc.edu.cn")
                                ? MOBILE_UA : PORTAL_DESKTOP_UA;
                        if (!wanted.equals(webView.getSettings().getUserAgentString())) {
                            webView.getSettings().setUserAgentString(wanted);
                            webView.post(webView::reload);
                        }
                    }
                }
                if (index == 2 && xsxkInitScript != null
                        && !xsxkInitScript.isEmpty()) {
                    webView.evaluateJavascript(xsxkInitScript, null);
                }
            }

            @Override
            public void onPageFinished(WebView webView, String url) {
                super.onPageFinished(webView, url);
                if (index == 1 && portalFitScript != null
                        && !portalFitScript.isEmpty()) {
                    webView.evaluateJavascript(portalFitScript, null);
                }
                if (index == 1 && serviceFitScript != null
                        && !serviceFitScript.isEmpty()) {
                    webView.evaluateJavascript(serviceFitScript, null);
                }
                if (index == 1 && jwappFitScript != null
                        && !jwappFitScript.isEmpty()) {
                    webView.evaluateJavascript(jwappFitScript, null);
                }
                if (index == 1 && !pendingServiceUrl.isEmpty()
                        && url != null && url.startsWith(APPAS_PREFIX)) {
                    waitForAppasLogin(0, webView);
                }
                if (index == 2) {
                    if (xsxkInitScript != null && !xsxkInitScript.isEmpty()) {
                        webView.evaluateJavascript(xsxkInitScript, null);
                    }
                    if (xsxkPageScript != null && !xsxkPageScript.isEmpty()) {
                        webView.evaluateJavascript(xsxkPageScript, null);
                    }
                    if (xsxkRestoreScript != null && !xsxkRestoreScript.isEmpty()) {
                        webView.evaluateJavascript(xsxkRestoreScript, null);
                    }
                }
                if (index == 3 && laundryFilterScript != null
                        && !laundryFilterScript.isEmpty()) {
                    webView.evaluateJavascript(laundryFilterScript, null);
                }
            }

            @Override
            public void onReceivedError(WebView webView, WebResourceRequest request,
                                        WebResourceError error) {
                super.onReceivedError(webView, request, error);
                if (index == 1 && request != null && request.isForMainFrame()) {
                    showPortalLoadError();
                }
            }

            @Override
            public void onReceivedHttpError(WebView webView, WebResourceRequest request,
                                           android.webkit.WebResourceResponse errorResponse) {
                super.onReceivedHttpError(webView, request, errorResponse);
                if (index == 1 && request != null && request.isForMainFrame()
                        && errorResponse != null && errorResponse.getStatusCode() >= 400) {
                    showPortalLoadError();
                }
            }
        });
        view.setWebChromeClient(new WebChromeClient() {
            @Override
            public boolean onConsoleMessage(android.webkit.ConsoleMessage message) {
                appendLog("[console] " + message.message());
                return true;
            }
        });
        WebView.setWebContentsDebuggingEnabled(true);
        return view;
    }

    private String mapApaasToAppas(String url) {
        if (url != null && url.startsWith(APAAS_PREFIX)) {
            return APPAS_PREFIX + "app/" + url.substring(APAAS_PREFIX.length());
        }
        return "";
    }

    private boolean isAppasTargetUrl(String url) {
        return url != null && url.startsWith(APPAS_PREFIX)
                && !url.equals(APPAS_HOME_URL);
    }

    private String upgradeInsecureEhallUrl(String url) {
        String prefix = "http://ehall.njxzc.edu.cn/";
        if (url != null && url.startsWith(prefix)) {
            return "https://ehall.njxzc.edu.cn/" + url.substring(prefix.length());
        }
        return url;
    }

    private void waitForAppasLogin(int attempt, WebView webView) {
        if (pendingServiceUrl.isEmpty()) {
            return;
        }
        webView.evaluateJavascript(
                "(function(){try{return localStorage.getItem('pro__Access-Token')"
                        + "||localStorage.getItem('pro__userInfo')||'';}catch(e){return '';}})()",
                value -> {
                    if (pendingServiceUrl.isEmpty()) {
                        return;
                    }
                    String text = value == null ? "" : value;
                    if (text.length() >= 2 && text.startsWith("\"") && text.endsWith("\"")) {
                        text = text.substring(1, text.length() - 1);
                    }
                    if (!text.isEmpty() && !text.equals("null")) {
                        String target = pendingServiceUrl;
                        pendingServiceUrl = "";
                        appasReady = true;
                        webView.loadUrl(target);
                        return;
                    }
                    if (attempt < 20) {
                        mainHandler.postDelayed(() -> waitForAppasLogin(attempt + 1, webView), 500);
                    } else {
                        String target = pendingServiceUrl;
                        pendingServiceUrl = "";
                        appasReady = true;
                        webView.loadUrl(target);
                    }
                });
    }

    private String readAsset(String name) {
        try (InputStream input = getAssets().open(name)) {
            return readStream(input);
        } catch (Exception error) {
            return "";
        }
    }

    private void appendLog(String line) {
        synchronized (consoleLog) {
            consoleLog.append(line).append('\n');
            if (consoleLog.length() > 20000) {
                consoleLog.delete(0, consoleLog.length() - 20000);
            }
        }
    }

    private View createPortalErrorView() {
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setGravity(Gravity.CENTER);
        box.setBackgroundColor(Color.WHITE);
        box.setPadding(32, 48, 32, 48);

        TextView title = new TextView(this);
        title.setText("统一身份认证页加载失败");
        title.setTextColor(Color.rgb(31, 41, 55));
        title.setTextSize(20);
        title.setGravity(Gravity.CENTER);
        box.addView(title);

        TextView detail = new TextView(this);
        detail.setText("请检查网络连接后重试，或确认能否打开学校融合门户。");
        detail.setTextColor(Color.rgb(107, 114, 128));
        detail.setTextSize(14);
        detail.setGravity(Gravity.CENTER);
        detail.setPadding(0, 14, 0, 22);
        box.addView(detail);

        Button retry = new Button(this);
        retry.setText("重新加载");
        retry.setAllCaps(false);
        retry.setTextColor(Color.WHITE);
        retry.setBackgroundColor(Color.rgb(11, 87, 208));
        retry.setOnClickListener(v -> {
            portalLoadFailed = false;
            if (portalErrorView != null) {
                portalErrorView.setVisibility(View.GONE);
            }
            webViews[1].reload();
        });
        LinearLayout.LayoutParams buttonParams = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        box.addView(retry, buttonParams);
        return box;
    }

    private void showPortalLoadError() {
        portalLoadFailed = true;
        mainHandler.post(() -> {
            if (portalErrorView != null) {
                portalErrorView.setVisibility(currentTab == 1 ? View.VISIBLE : View.GONE);
            }
        });
    }

    private void selectTab(int index) {
        currentTab = index;
        for (int i = 0; i < webViews.length; i++) {
            boolean selected = i == index;
            webViews[i].setVisibility(selected ? View.VISIBLE : View.GONE);
            tabViews[i].setTextColor(selected ? Color.rgb(11, 87, 208) : Color.rgb(75, 85, 99));
            tabViews[i].setTypeface(null, selected ? android.graphics.Typeface.BOLD
                    : android.graphics.Typeface.NORMAL);
        }
        if (portalErrorView != null) {
            portalErrorView.setVisibility(index == 1 && portalLoadFailed ? View.VISIBLE : View.GONE);
        }
    }

    @Override
    public void onBackPressed() {
        WebView view = webViews[currentTab];
        if (view.canGoBack()) {
            view.goBack();
        } else {
            super.onBackPressed();
        }
    }

    @Override
    protected void onPause() {
        CookieManager.getInstance().flush();
        super.onPause();
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == REQ_STORAGE_QR && grantResults.length > 0
                && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
            pendingQrSave = false;
            saveQrToGalleryInternal();
        } else if (requestCode == REQ_STORAGE_QR) {
            pendingQrSave = false;
            Toast.makeText(this, "未授权存储权限，无法保存二维码", Toast.LENGTH_LONG).show();
        }
    }

    private void saveQrToGalleryInternal() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q
                && checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE)
                != PackageManager.PERMISSION_GRANTED) {
            pendingQrSave = true;
            requestPermissions(new String[]{Manifest.permission.WRITE_EXTERNAL_STORAGE}, REQ_STORAGE_QR);
            return;
        }
        new Thread(() -> {
            try {
                Bitmap bitmap;
                try (InputStream input = getAssets().open("psc_ticket_qr.png")) {
                    bitmap = BitmapFactory.decodeStream(input);
                }
                if (bitmap == null) {
                    throw new IOException("二维码资源读取失败");
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    ContentValues values = new ContentValues();
                    values.put(MediaStore.Images.Media.DISPLAY_NAME, "psc-ticket-qr-" + System.currentTimeMillis() + ".png");
                    values.put(MediaStore.Images.Media.MIME_TYPE, "image/png");
                    values.put(MediaStore.Images.Media.RELATIVE_PATH,
                            Environment.DIRECTORY_PICTURES + "/南晓学生聚合办");
                    Uri uri = getContentResolver().insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values);
                    if (uri == null) {
                        throw new IOException("无法创建相册文件");
                    }
                    try (OutputStream output = getContentResolver().openOutputStream(uri)) {
                        if (output == null) {
                            throw new IOException("无法写入相册文件");
                        }
                        bitmap.compress(Bitmap.CompressFormat.PNG, 100, output);
                    }
                } else {
                    File dir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES);
                    if (!dir.exists() && !dir.mkdirs()) {
                        throw new IOException("无法创建相册目录");
                    }
                    File file = new File(dir, "psc-ticket-qr-" + System.currentTimeMillis() + ".png");
                    try (FileOutputStream output = new FileOutputStream(file)) {
                        bitmap.compress(Bitmap.CompressFormat.PNG, 100, output);
                    }
                    MediaScannerConnection.scanFile(this,
                            new String[]{file.getAbsolutePath()}, new String[]{"image/png"}, null);
                }
                mainHandler.post(() -> Toast.makeText(this, "二维码已保存到相册", Toast.LENGTH_SHORT).show());
            } catch (Exception error) {
                mainHandler.post(() -> Toast.makeText(this,
                        "保存失败：" + error.getMessage(), Toast.LENGTH_LONG).show());
            }
        }).start();
    }

    private class AndroidBridge {
        @JavascriptInterface
        public void openUrl(String url) {
            try {
                startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url)));
            } catch (Exception ignored) {
            }
        }

        @JavascriptInterface
        public void openLaundry() {
            runOnUiThread(() -> {
                // 打开胖乖订单页。后续版本会继续加入订单过滤和完成提醒。
                webViews[3].loadUrl(LAUNDRY_URL);
            });
        }

        @JavascriptInterface
        public void openWashHome() {
            runOnUiThread(() -> webViews[3].loadUrl("file:///android_asset/wash.html"));
        }

        @JavascriptInterface
        public void toast(String text) {
            runOnUiThread(() -> Toast.makeText(MainActivity.this, text, Toast.LENGTH_SHORT).show());
        }

        @JavascriptInterface
        public void saveQrToGallery() {
            runOnUiThread(() -> {
                if (pendingQrSave) {
                    return;
                }
                saveQrToGalleryInternal();
            });
        }

        @JavascriptInterface
        public void shareLog() {
            runOnUiThread(() -> {
                StringBuilder text = new StringBuilder();
                text.append("南晓学生聚合办 应用日志\n");
                text.append("生成时间：").append(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss",
                        Locale.CHINA).format(new Date())).append('\n');
                text.append("应用版本：").append(appVersionText()).append('\n');
                text.append("包名：").append(getPackageName()).append('\n');
                text.append("设备：").append(Build.MANUFACTURER).append(' ').append(Build.MODEL).append('\n');
                text.append("Android：").append(Build.VERSION.RELEASE)
                        .append(" / API ").append(Build.VERSION.SDK_INT).append('\n');
                text.append("当前页签：").append(TAB_LABELS[currentTab]).append('\n');
                for (int i = 0; i < webViews.length; i++) {
                    String url = webViews[i].getUrl();
                    if (url != null && !url.isEmpty()) {
                        text.append("页面[").append(TAB_LABELS[i]).append("]：")
                                .append(url).append('\n');
                    }
                }
                synchronized (consoleLog) {
                    text.append("最近日志：\n").append(consoleLog);
                }
                text.append("\n注意：日志可能包含访问地址等排查信息，请谨慎分享。\n");
                Intent share = new Intent(Intent.ACTION_SEND);
                share.setType("text/plain");
                share.putExtra(Intent.EXTRA_SUBJECT, "南晓学生聚合办应用日志");
                share.putExtra(Intent.EXTRA_TEXT, text.toString());
                startActivity(Intent.createChooser(share, "分享应用日志"));
            });
        }

        @JavascriptInterface
        public void loadExams() {
            runOnUiThread(() -> startExamFetch(true));
        }

        @JavascriptInterface
        public void loadSchoolCalendar() {
            runOnUiThread(() -> new Thread(() -> {
                try {
                    String json = SchoolCalendarService.load();
                    deliverSchoolCalendar(json, true);
                } catch (Exception error) {
                    appendLog("[school-calendar] refresh failed: " + error.getMessage());
                    deliverSchoolCalendar("", false);
                }
            }).start());
        }
    }

    private void deliverSchoolCalendar(String json, boolean success) {
        String script = "window.onSchoolCalendar(" + JSONObject.quote(json) + ","
                + success + ")";
        mainHandler.post(() -> {
            try {
                webViews[0].evaluateJavascript(script, null);
            } catch (Exception ignored) {
            }
        });
    }

    private class LaundryBridge {
        @JavascriptInterface
        public void scheduleOrderReminder(String payloadString) {
            try {
                JSONObject payload = new JSONObject(payloadString);
                String id = payload.optString("id", "");
                long remainingSeconds = payload.optLong("remainingSeconds", 0L);
                if (id.isEmpty() || remainingSeconds <= 0L) {
                    return;
                }
                long dueAt = System.currentTimeMillis() + remainingSeconds * 1000L;
                Intent intent = new Intent(MainActivity.this, LaundryAlarmReceiver.class);
                intent.putExtra("id", id);
                intent.putExtra("shop", payload.optString("shop", ""));
                intent.putExtra("machine", payload.optString("machine", ""));
                intent.putExtra("service", payload.optString("service", ""));
                PendingIntent pendingIntent = PendingIntent.getBroadcast(
                        MainActivity.this, id.hashCode(), intent,
                        PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
                AlarmManager alarmManager =
                        (AlarmManager) getSystemService(Context.ALARM_SERVICE);
                if (alarmManager == null) {
                    return;
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
                        && alarmManager.canScheduleExactAlarms()) {
                    alarmManager.setExactAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP, dueAt, pendingIntent);
                } else {
                    alarmManager.setAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP, dueAt, pendingIntent);
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU
                        && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)
                        != PackageManager.PERMISSION_GRANTED) {
                    runOnUiThread(() -> requestPermissions(
                            new String[]{Manifest.permission.POST_NOTIFICATIONS},
                            REQ_NOTIFICATIONS));
                }
                appendLog("[laundry] reminder scheduled for " + dueAt);
            } catch (Exception error) {
                appendLog("[laundry] reminder schedule failed: " + error.getMessage());
            }
        }

        @JavascriptInterface
        public void loadMachines() {
            runOnUiThread(() -> {
                deliverMachines("", "正在读取空闲机位…", true);
                new Thread(() -> {
                    try {
                        String groups = fetchMachineGroups();
                        deliverMachines(groups, "", false);
                    } catch (Exception error) {
                        deliverMachines("", "机位读取失败，请稍后重试", false);
                    }
                }).start();
            });
        }
    }

    private class XsxkBridge {
        private static final long TOKEN_MAX_AGE_MS = 30L * 24L * 60L * 60L * 1000L;

        private SharedPreferences prefs() {
            return getSharedPreferences("campus_xsxk", MODE_PRIVATE);
        }

        @JavascriptInterface
        public String getToken() {
            SharedPreferences preferences = prefs();
            String token = preferences.getString("token", "");
            long savedAt = preferences.getLong("savedAt", 0L);
            if (token.isEmpty() || savedAt <= 0L
                    || System.currentTimeMillis() - savedAt > TOKEN_MAX_AGE_MS) {
                if (!token.isEmpty()) {
                    preferences.edit().clear().apply();
                }
                return "";
            }
            return token;
        }

        @JavascriptInterface
        public void saveToken(String token) {
            if (token == null || token.isEmpty()) {
                return;
            }
            prefs().edit().putString("token", token)
                    .putLong("savedAt", System.currentTimeMillis()).apply();
        }

        @JavascriptInterface
        public void clearToken() {
            prefs().edit().clear().apply();
        }
    }

    private void deliverMachines(String json, String message, boolean loading) {
        String script = "window.onMachines(" + JSONObject.quote(json) + ","
                + JSONObject.quote(message) + "," + loading + ")";
        mainHandler.post(() -> {
            try {
                webViews[3].evaluateJavascript(script, null);
            } catch (Exception ignored) {
            }
        });
    }

    private String fetchMachineGroups() throws Exception {
        String storeId = "202008151143140000013977411588";
        String typeText = postForm("https://userapi.qiekj.com/machineModel/nearByList",
                "", "shopId=" + URLEncoder.encode(storeId, "UTF-8"));
        JSONObject typeRoot = new JSONObject(typeText);
        if (typeRoot.optInt("code", -1) != 0) {
            throw new IOException("机器类型加载失败");
        }
        JSONObject typeData = typeRoot.optJSONObject("data");
        JSONArray types = typeData == null ? null : typeData.optJSONArray("items");
        JSONArray resultTypes = new JSONArray();
        if (types != null) {
            for (int i = 0; i < types.length(); i++) {
                JSONObject type = types.optJSONObject(i);
                if (type == null) {
                    continue;
                }
                String typeId = type.optString("machineTypeId", "");
                JSONObject resultType = new JSONObject();
                resultType.put("id", typeId);
                resultType.put("name", type.optString("machineTypeName", ""));
                resultType.put("idle", type.optInt("idleCount", 0));
                resultType.put("working", type.optInt("workingCount", 0));
                resultType.put("groups", fetchMachinesForType(storeId, typeId));
                resultTypes.put(resultType);
            }
        }
        JSONObject root = new JSONObject();
        root.put("storeName", "洗135-晓庄学院");
        root.put("types", resultTypes);
        return root.toString();
    }

    private JSONArray fetchMachinesForType(String storeId, String typeId) throws Exception {
        Map<String, JSONArray> groups = new LinkedHashMap<>();
        for (int page = 1; page <= 10; page++) {
            String body = "shopId=" + URLEncoder.encode(storeId, "UTF-8")
                    + "&machineTypeId=" + URLEncoder.encode(typeId, "UTF-8")
                    + "&pageSize=50&goodsPage=" + page;
            String text = postForm("https://userapi.qiekj.com/machineModel/near/machines",
                    "", body);
            JSONObject root = new JSONObject(text);
            if (root.optInt("code", -1) != 0) {
                throw new IOException("机器列表加载失败");
            }
            JSONObject data = root.optJSONObject("data");
            JSONArray items = data == null ? null : data.optJSONArray("items");
            if (items == null || items.length() == 0) {
                break;
            }
            for (int i = 0; i < items.length(); i++) {
                JSONObject item = items.optJSONObject(i);
                if (item == null || item.optInt("status", 0) != 1) {
                    continue;
                }
                String name = item.optString("name", "");
                String area = machineArea(name);
                JSONArray machines = groups.get(area);
                if (machines == null) {
                    machines = new JSONArray();
                    groups.put(area, machines);
                }
                JSONObject machine = new JSONObject();
                machine.put("id", item.optString("id", ""));
                machine.put("name", name);
                machines.put(machine);
            }
        }
        List<String> areas = new ArrayList<>(groups.keySet());
        Collections.sort(areas, new Comparator<String>() {
            @Override
            public int compare(String left, String right) {
                int rank = areaRank(left) - areaRank(right);
                return rank != 0 ? rank : left.compareTo(right);
            }
        });
        JSONArray result = new JSONArray();
        for (String area : areas) {
            JSONArray machines = groups.get(area);
            List<JSONObject> sorted = new ArrayList<>();
            for (int i = 0; i < machines.length(); i++) {
                JSONObject machine = machines.optJSONObject(i);
                if (machine != null) {
                    sorted.add(machine);
                }
            }
            Collections.sort(sorted, new Comparator<JSONObject>() {
                @Override
                public int compare(JSONObject left, JSONObject right) {
                    int number = machineNumber(left.optString("name"))
                            - machineNumber(right.optString("name"));
                    return number != 0 ? number
                            : left.optString("name").compareTo(right.optString("name"));
                }
            });
            JSONArray sortedMachines = new JSONArray();
            for (JSONObject machine : sorted) {
                sortedMachines.put(machine);
            }
            JSONObject group = new JSONObject();
            group.put("area", area);
            group.put("machines", sortedMachines);
            result.put(group);
        }
        return result;
    }

    private String machineArea(String name) {
        Matcher letter = Pattern.compile("([A-Za-z])区").matcher(name);
        if (letter.find()) {
            return letter.group(1).toUpperCase(Locale.ROOT) + "区";
        }
        Matcher chinese = Pattern.compile("([\\u4e00-\\u9fa5])区").matcher(name);
        if (chinese.find()) {
            return chinese.group(1) + "区";
        }
        return "其他";
    }

    private int areaRank(String area) {
        if (area.length() == 2 && area.endsWith("区")) {
            char code = area.charAt(0);
            if (code >= 'A' && code <= 'Z') {
                return code - 'A';
            }
        }
        return 100;
    }

    private int machineNumber(String name) {
        Matcher matcher = Pattern.compile("(\\d+)\\s*号").matcher(name);
        if (matcher.find()) {
            try {
                return Integer.parseInt(matcher.group(1));
            } catch (Exception ignored) {
            }
        }
        return 9999;
    }

    private String appVersionText() {
        try {
            return getPackageManager().getPackageInfo(getPackageName(), 0).versionName;
        } catch (Exception error) {
            return "1.0.0";
        }
    }

    private String getEhallCookie() {
        CookieManager cm = CookieManager.getInstance();
        String cookie = cm.getCookie(EHAIL_COOKIE_URL);
        if (cookie == null || cookie.isEmpty()) {
            cookie = cm.getCookie("https://ehall.njxzc.edu.cn/");
        }
        return cookie == null ? "" : cookie;
    }

    private void startExamFetch(boolean allowWarmup) {
        String portalUrl;
        try {
            portalUrl = webViews[1].getUrl();
        } catch (Exception error) {
            portalUrl = "";
        }
        if (portalUrl == null || portalUrl.contains("authserver.njxzc.edu.cn")) {
            deliverExams("[]", "请先到门户登录学校统一身份认证");
            return;
        }
        final String cookie = getEhallCookie();
        if (cookie.isEmpty()) {
            deliverExams("[]", "请先到门户登录学校统一身份认证");
            return;
        }
        new Thread(() -> {
            try {
                String json = fetchExamJson(cookie);
                deliverExams(json, json.equals("[]") ? "未找到考试安排" : "已读取考试安排");
            } catch (Exception error) {
                if (allowWarmup) {
                    runOnUiThread(() -> {
                        injectJwappWarmup();
                        mainHandler.postDelayed(() -> startExamFetch(false), 6000);
                    });
                } else {
                    deliverExams("[]", "读取失败，请确认已登录融合门户后重试");
                }
            }
        }).start();
    }

    private void injectJwappWarmup() {
        try {
            String script = "(function(){try{"
                    + "var id='__android_jwapp_warmup';var old=document.getElementById(id);"
                    + "if(old&&old.parentNode){old.parentNode.removeChild(old);}"
                    + "var service='https://ehall.njxzc.edu.cn/jwapp/sys/studentWdksapApp/modules/wdksap/dqxnxq.do';"
                    + "var f=document.createElement('iframe');f.id=id;f.style.display='none';"
                    + "f.src='https://authserver.njxzc.edu.cn/authserver/login?service='+encodeURIComponent(service)+'&_t='+Date.now();"
                    + "(document.body||document.documentElement).appendChild(f);"
                    + "var g=document.createElement('iframe');g.style.display='none';"
                    + "g.src='https://ehall.njxzc.edu.cn/jwapp/sys/studentWdksapApp/*default/index.do?campus_warmup='+Date.now();"
                    + "(document.body||document.documentElement).appendChild(g);"
                    + "setTimeout(function(){try{if(f.parentNode)f.parentNode.removeChild(f);if(g.parentNode)g.parentNode.removeChild(g);}catch(e){}},15000);"
                    + "return 'ok';}catch(e){return 'err';}})()";
            webViews[1].evaluateJavascript(script, null);
        } catch (Exception ignored) {
        }
    }

    private void deliverExams(String json, String message) {
        String script = "window.onExams("
                + JSONObject.quote(json) + "," + JSONObject.quote(message) + ")";
        mainHandler.post(() -> {
            try {
                webViews[0].evaluateJavascript(script, null);
            } catch (Exception ignored) {
            }
        });
    }

    private String fetchExamJson(String cookie) throws Exception {
        String semesterResponse = postForm(
                EXAM_API + "/modules/wdksap/dqxnxq.do", cookie, "");
        JSONObject semesterRoot = new JSONObject(semesterResponse);
        JSONObject semesterDatas = semesterRoot.optJSONObject("datas");
        JSONObject semesterObject = semesterDatas == null ? null
                : semesterDatas.optJSONObject("dqxnxq");
        JSONArray semesterRows = semesterObject == null ? null
                : semesterObject.optJSONArray("rows");
        if (semesterRows == null || semesterRows.length() == 0) {
            return "[]";
        }
        String semesterCode = semesterRows.optJSONObject(0).optString("DM", "");

        JSONObject request = new JSONObject();
        request.put("XNXQDM", semesterCode);
        request.put("*order", "-KSRQ,-KSSJMS");
        String param = "requestParamStr=" + URLEncoder.encode(request.toString(), "UTF-8");
        String response = postForm(EXAM_API + "/WdksapController/cxxsksap.do", cookie, param);
        JSONObject root = new JSONObject(response);
        JSONObject datas = root.optJSONObject("datas");
        JSONObject examsObject = datas == null ? null : datas.optJSONObject("cxxsksap");
        JSONArray rows = examsObject == null ? null : examsObject.optJSONArray("rows");
        if (rows == null) {
            return "[]";
        }

        String today = dateKey(new Date());
        List<JSONObject> list = new ArrayList<>();
        for (int i = 0; i < rows.length(); i++) {
            JSONObject row = rows.optJSONObject(i);
            if (row == null) {
                continue;
            }
            String date = row.optString("KSRQ", "");
            if (date.isEmpty()) {
                continue;
            }
            JSONObject item = new JSONObject();
            item.put("id", row.optString("KSRWID", date + "-" + row.optString("KCM", "")));
            item.put("course", row.optString("KCM", ""));
            item.put("date", date);
            item.put("dateLabel", date);
            item.put("timeLabel", row.optString("KSSJMS", ""));
            item.put("weekday", "");
            item.put("room", row.optString("JASMC", ""));
            item.put("seat", row.optString("ZWH", ""));
            item.put("teacher", row.optString("ZJJSXM", ""));
            item.put("examName", row.optString("KSMC", ""));
            item.put("upcoming", date.compareTo(today) >= 0);
            list.add(item);
        }
        Collections.sort(list, new Comparator<JSONObject>() {
            @Override
            public int compare(JSONObject left, JSONObject right) {
                int dateCompare = left.optString("date").compareTo(right.optString("date"));
                if (dateCompare != 0) {
                    return dateCompare;
                }
                return left.optString("timeLabel").compareTo(right.optString("timeLabel"));
            }
        });
        JSONArray result = new JSONArray();
        for (JSONObject item : list) {
            result.put(item);
        }
        return result.toString();
    }

    private String postForm(String url, String cookie, String body) throws Exception {
        HttpURLConnection connection = (HttpURLConnection) new URL(url).openConnection();
        connection.setRequestMethod("POST");
        connection.setConnectTimeout(10000);
        connection.setReadTimeout(15000);
        connection.setDoOutput(true);
        connection.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");
        connection.setRequestProperty("phoneBrand", "OTHER");
        connection.setRequestProperty("User-Agent",
                "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 "
                        + "(KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36");
        if (!cookie.isEmpty()) {
            connection.setRequestProperty("Cookie", cookie);
        }
        byte[] payload = body.getBytes(StandardCharsets.UTF_8);
        connection.setFixedLengthStreamingMode(payload.length);
        try (OutputStream output = connection.getOutputStream()) {
            output.write(payload);
        }
        int status = connection.getResponseCode();
        InputStream input = status >= 400 ? connection.getErrorStream() : connection.getInputStream();
        String text = readStream(input);
        connection.disconnect();
        if (status != 200) {
            throw new IOException("HTTP " + status);
        }
        if (text.isEmpty() || !text.trim().startsWith("{")) {
            throw new IOException("LOGIN_REQUIRED");
        }
        return text;
    }

    private String readStream(InputStream input) throws IOException {
        if (input == null) {
            return "";
        }
        try (InputStream stream = input; ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[4096];
            int count;
            while ((count = stream.read(buffer)) != -1) {
                output.write(buffer, 0, count);
            }
            return output.toString("UTF-8");
        }
    }

    private String dateKey(Date date) {
        SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd", Locale.CHINA);
        format.setTimeZone(TimeZone.getDefault());
        return format.format(date);
    }
}
