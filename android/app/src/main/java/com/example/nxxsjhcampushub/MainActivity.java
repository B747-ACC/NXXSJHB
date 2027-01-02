package com.example.nxxsjhcampushub;

import android.Manifest;
import android.annotation.SuppressLint;
import android.app.Activity;
import android.app.AlarmManager;
import android.app.AlertDialog;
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
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.media.MediaScannerConnection;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.provider.MediaStore;
import android.text.TextUtils;
import android.util.Log;
import android.view.Gravity;
import android.view.MotionEvent;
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
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import com.tom_roush.pdfbox.android.PDFBoxResourceLoader;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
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
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.TimeZone;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class MainActivity extends Activity {
    private static final String PORTAL_URL = "https://ehall.njxzc.edu.cn/";
    private static final String XSXK_URL = "http://xsxk.njxzc.edu.cn/xsxk/profile/index.html";
    private static final String LAUNDRY_URL = "https://h5.qiekj.com/#/pages/order/orderList/orderList";
    private static final String LAUNDRY_LOGIN_URL = "https://h5.qiekj.com/login";
    private static final String LAUNDRY_STORE_ID = "202008151143140000013977411588";
    private static final String LAUNDRY_STORE_NAME = "洗135-晓庄学院";
    private static final String PANGHUAI_ALIPAY_URI =
            "alipays://platformapi/startapp?appId=2018072460764274";
    private static final String BATH_LXT_ALIPAY_URI =
            "alipays://platformapi/startapp?appId=2021002121631750&page=pages%2Fhome%2Findex";
    private static final String PORTAL_NAME = "南京晓庄学院融合门户";
    private static final long LOG_WINDOW_MS = 6L * 60L * 60L * 1000L;
    private static final int MAX_LOG_CHARS = 400000;

    private static final String[] TAB_LABELS = {
            "日历", "门户", "选课", "洗涤", "官网", "我的"
    };

    private static final String EXAM_API = "https://ehall.njxzc.edu.cn/jwapp/sys/studentWdksapApp";
    private static final String EXAM_SERVICE_ID = "1526222636891049984";
    private static final String EHAIL_COOKIE_URL = "https://ehall.njxzc.edu.cn/jwapp/";
    private static final String EXAM_CACHE_PREFS = "exam_cache";
    private static final String EXAM_CACHE_JSON = "exams_json";
    private static final String EXAM_CACHE_LABEL = "fetched_label";
    private static final int REQ_STORAGE_QR = 3001;
    private static final int REQ_EXPORT_LOG = 3003;

    private final WebView[] webViews = new WebView[TAB_LABELS.length];
    private final TextView[] tabViews = new TextView[TAB_LABELS.length];
    private final View[] tabIndicators = new View[TAB_LABELS.length];
    private final View[] tabRoots = new View[TAB_LABELS.length];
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
    private String laundryClearScript = "";
    private String portalFitScript = "";
    private String portalFrameFitScript = "";
    private String serviceFitScript = "";
    private String jwappFitScript = "";
    private String xsxkInitScript = "";
    private String xsxkPageScript = "";
    private String xsxkRestoreScript = "";
    private static final int REQ_NOTIFICATIONS = 3002;

    private LinearLayout portalRoot;
    private View portalFitButton;
    private boolean onAuthPage = false;
    private boolean sawAuthPage = false;
    private boolean jwappWarmupStarted = false;
    private long jwappBootstrapUntil = 0;

    private LinearLayout washRoot;
    private ScrollView washScroll;
    private View bathBody;
    private View laundryBody;
    private TextView bathToggle;
    private TextView laundryToggle;
    private TextView washTip;
    private TextView machineSummary;
    private TextView machineCurrentLine;
    private LinearLayout machineBoardBody;
    private TextView machineBoardToggle;
    private LinearLayout machineTypeRow;
    private LinearLayout machineAreaRow;
    private LinearLayout machineListBox;
    private boolean bathExpanded = true;
    private boolean laundryExpanded = true;
    private boolean machineBoardExpanded = false;
    private boolean machineBoardLoading = false;
    private String machineBoardError = "";
    private JSONArray machineTypes = new JSONArray();
    private String selectedMachineTypeId = "";
    private String selectedMachineArea = "全部";
    private JSONArray machineGroups = new JSONArray();

    private File pendingLogFile;
    private String pendingLogFileName = "";
    private boolean deleteLogOnResume = false;
    private boolean logExportInFlight = false;
    private LaundryBridge laundryBridge;

    private static final String MOBILE_UA =
            "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 "
                    + "(KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36";
    private static final String PORTAL_DESKTOP_UA =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
                    + "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36";
    private static final String APPAS_HOME_URL = "https://appas.appcasb.njxzc.edu.cn/";
    private static final String APPAS_PREFIX = "https://appas.appcasb.njxzc.edu.cn/";
    private static final String APAAS_PREFIX = "https://apaas.njxzc.edu.cn/app/";
    private static final int MATCH = ViewGroup.LayoutParams.MATCH_PARENT;
    private static final int WRAP = ViewGroup.LayoutParams.WRAP_CONTENT;
    private static final long COOKIE_MAX_AGE_SECONDS = 7L * 24L * 60L * 60L;
    private static final long SNAPSHOT_MAX_AGE_MS = 7L * 24L * 60L * 60L * 1000L;
    private static final String[][] COOKIE_GROUPS = {
            {"https://authserver.njxzc.edu.cn/", "/"},
            {"https://authserver.njxzc.edu.cn/authserver/login", "/authserver"},
            {"https://ehall.njxzc.edu.cn/", "/"},
            {"https://ehall.njxzc.edu.cn/xsnew/index.html", "/xsnew"},
            {"https://ehall.njxzc.edu.cn/jwapp/", "/jwapp"},
            {"https://ehall.njxzc.edu.cn/jwapp/sys/studentWdksapApp/", "/jwapp/sys/studentWdksapApp"},
            {"https://appas.appcasb.njxzc.edu.cn/", "/"},
            {"http://xsxk.njxzc.edu.cn/", "/"},
            {"http://xsxk.njxzc.edu.cn/xsxk", "/xsxk"}
    };
    private static final String REMEMBER_ME_SCRIPT =
            "(function(){try{var boxes=document.querySelectorAll('#rememberMe');"
                    + "for(var i=0;i<boxes.length;i++){boxes[i].checked=true;"
                    + "var wrap=boxes[i].closest?boxes[i].closest('.rememberme-main'):null;"
                    + "if(wrap){wrap.classList.remove('hide');wrap.style.display='flex';"
                    + "wrap.style.alignItems='center';wrap.style.margin='6px 0 10px';"
                    + "wrap.style.fontSize='13px';wrap.style.color='#555555';}}}catch(e){}})();";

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
        laundryClearScript = readAsset("laundry_clear_account.js");
        portalFitScript = readAsset("portal_fit.js");
        portalFrameFitScript = readAsset("portal_frame_fit.js");
        serviceFitScript = readAsset("service_fit.js");
        jwappFitScript = readAsset("jwapp_fit.js");
        xsxkInitScript = readAsset("xsxk_init.js");
        xsxkPageScript = readAsset("xsxk_page.js");
        xsxkRestoreScript = readAsset("xsxk_restore.js");
        restoreSessionCookieSnapshot();

        FrameLayout root = new FrameLayout(this);
        root.setBackgroundColor(Color.rgb(245, 246, 248));

        LinearLayout column = new LinearLayout(this);
        column.setOrientation(LinearLayout.VERTICAL);
        root.addView(column, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        content = new FrameLayout(this);
        column.addView(content, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        // 底部 tab 栏与鸿蒙版一致：白色、高 62dp；文字 14sp，选中 #0B57D0 + Medium，
        // 未选中 #6B7280 + Regular；选中项文字下方 18x2dp 的蓝色短下划线。
        LinearLayout navigation = new LinearLayout(this);
        navigation.setOrientation(LinearLayout.HORIZONTAL);
        navigation.setBackgroundColor(Color.WHITE);
        navigation.setPadding(0, 0, 0, 0);
        column.addView(navigation, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, dp(62)));

        for (int i = 0; i < TAB_LABELS.length; i++) {
            final int index = i;
            LinearLayout tabBox = new LinearLayout(this);
            tabBox.setOrientation(LinearLayout.VERTICAL);
            tabBox.setGravity(Gravity.CENTER);
            tabBox.setOnClickListener(v -> onTabClicked(index));

            TextView tab = new TextView(this);
            tab.setText(TAB_LABELS[i]);
            tab.setGravity(Gravity.CENTER);
            tab.setTextSize(14);
            tab.setIncludeFontPadding(false);
            tabViews[i] = tab;
            tabBox.addView(tab, new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT));

            View indicator = new View(this);
            indicator.setBackgroundColor(Color.parseColor("#0B57D0"));
            LinearLayout.LayoutParams indicatorParams = new LinearLayout.LayoutParams(dp(18), dp(2));
            indicatorParams.topMargin = dp(6);
            tabBox.addView(indicator, indicatorParams);
            tabIndicators[i] = indicator;

            navigation.addView(tabBox, new LinearLayout.LayoutParams(
                    0, ViewGroup.LayoutParams.MATCH_PARENT, 1f));
        }

        for (int i = 0; i < TAB_LABELS.length; i++) {
            webViews[i] = createWebView(i);
        }

        portalErrorView = createPortalErrorView();
        portalErrorView.setVisibility(View.GONE);
        portalRoot = buildPortalRoot();
        washRoot = buildWashRoot();

        for (int i = 0; i < TAB_LABELS.length; i++) {
            View tabRoot;
            if (i == 1) {
                tabRoot = portalRoot;
            } else if (i == 3) {
                tabRoot = washRoot;
            } else {
                tabRoot = webViews[i];
            }
            tabRoots[i] = tabRoot;
            content.addView(tabRoot, new FrameLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
            tabRoot.setVisibility(i == 0 ? View.VISIBLE : View.GONE);
        }

        webViews[0].loadUrl("file:///android_asset/calendar.html");
        webViews[1].loadUrl(PORTAL_URL);
        webViews[2].loadUrl(XSXK_URL);
        webViews[3].loadUrl(LAUNDRY_URL);
        webViews[4].loadUrl("file:///android_asset/official.html");
        webViews[5].loadUrl("file:///android_asset/my.html");

        setContentView(root);
        selectTab(0);
    }

    private int dp(int value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }

    private GradientDrawable roundBg(int color, int radiusDp) {
        GradientDrawable drawable = new GradientDrawable();
        drawable.setColor(color);
        drawable.setCornerRadius(dp(radiusDp));
        return drawable;
    }

    private TextView textView(String text, int sizeSp, int color, boolean bold) {
        TextView view = new TextView(this);
        view.setText(text);
        view.setTextSize(sizeSp);
        view.setTextColor(color);
        if (bold) {
            view.setTypeface(null, Typeface.BOLD);
        }
        return view;
    }

    private TextView makePillButton(String text, int sizeSp) {
        TextView view = textView(text, sizeSp, Color.rgb(11, 87, 208), false);
        view.setGravity(Gravity.CENTER);
        view.setPadding(dp(12), dp(7), dp(12), dp(7));
        view.setBackground(roundBg(Color.rgb(237, 243, 255), 10));
        view.setClickable(true);
        return view;
    }

    private TextView makeActionButton(String text, int bgColor, int fgColor,
                                      int heightDp, int radiusDp, Runnable onClick) {
        TextView view = textView(text, 14, fgColor, true);
        view.setGravity(Gravity.CENTER);
        view.setBackground(roundBg(bgColor, radiusDp));
        view.setClickable(true);
        view.setOnClickListener(v -> onClick.run());
        return view;
    }

    private View spacer(int heightDp) {
        View view = new View(this);
        view.setLayoutParams(new LinearLayout.LayoutParams(1, dp(heightDp)));
        return view;
    }

    private LinearLayout.LayoutParams lpm(int width, int height,
                                         int leftDp, int topDp, int rightDp, int bottomDp) {
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(width, height);
        params.setMargins(dp(leftDp), dp(topDp), dp(rightDp), dp(bottomDp));
        return params;
    }

    private LinearLayout.LayoutParams centeredParams(int topDp, int bottomDp) {
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(MATCH, WRAP);
        params.setMargins(0, dp(topDp), 0, dp(bottomDp));
        return params;
    }

    // ---------------- 门户页签 ----------------

    private LinearLayout buildPortalRoot() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(Color.rgb(245, 246, 248));

        LinearLayout header = new LinearLayout(this);
        header.setOrientation(LinearLayout.HORIZONTAL);
        header.setGravity(Gravity.CENTER_VERTICAL);
        header.setBackgroundColor(Color.WHITE);
        header.setPadding(dp(16), dp(10), dp(12), dp(10));
        root.addView(header, new LinearLayout.LayoutParams(MATCH, WRAP));

        TextView title = textView(PORTAL_NAME, 17, Color.rgb(31, 41, 55), true);
        title.setMaxLines(1);
        title.setEllipsize(TextUtils.TruncateAt.END);
        header.addView(title, new LinearLayout.LayoutParams(0, WRAP, 1f));

        TextView fit = makePillButton("适屏", 13);
        fit.setOnClickListener(v -> fitPortalToScreen());
        header.addView(fit);
        portalFitButton = fit;

        TextView refresh = makePillButton("刷新", 13);
        refresh.setOnClickListener(v -> {
            try {
                webViews[1].reload();
            } catch (Exception ignored) {
            }
        });
        header.addView(refresh, lpm(WRAP, WRAP, 8, 0, 0, 0));

        FrameLayout frame = new FrameLayout(this);
        root.addView(frame, new LinearLayout.LayoutParams(MATCH, 0, 1f));
        frame.addView(webViews[1], new FrameLayout.LayoutParams(MATCH, MATCH));
        frame.addView(portalErrorView, new FrameLayout.LayoutParams(MATCH, MATCH));
        return root;
    }

    private void updatePortalHeader() {
        if (portalFitButton != null) {
            portalFitButton.setVisibility(onAuthPage ? View.GONE : View.VISIBLE);
        }
    }

    private void fitPortalToScreen() {
        if (onAuthPage) {
            return;
        }
        evalIn(1, portalFitScript);
        evalIn(1, portalFrameFitScript);
        evalIn(1, serviceFitScript);
        evalIn(1, jwappFitScript);
    }

    private void evalIn(int index, String script) {
        if (script == null || script.isEmpty()) {
            return;
        }
        try {
            webViews[index].evaluateJavascript(script, null);
        } catch (Exception ignored) {
        }
    }

    private void scrollPortalToTop() {
        evalIn(1, "(function(){try{window.scrollTo(0,0);}catch(e){}try{"
                + "var f=document.querySelector('iframe');if(!f){return;}"
                + "try{f.contentWindow.scrollTo(0,0);}catch(e){}"
                + "var d=f.contentDocument;var nodes=d.querySelectorAll('.__panel,.__view,.con-scroll,.content__wrapper,.home');"
                + "for(var i=0;i<nodes.length;i++){nodes[i].scrollTop=0;}}catch(e){}})();");
    }

    private void resetPortalTab() {
        pendingServiceUrl = "";
        try {
            String currentUrl = webViews[1].getUrl();
            if (currentUrl != null && currentUrl.contains("/xsnew/index.html")) {
                String hash = "";
                int hashIndex = currentUrl.indexOf('#');
                if (hashIndex >= 0) {
                    hash = currentUrl.substring(hashIndex);
                }
                boolean isHome = hash.isEmpty() || hash.equals("#/") || hash.equals("#/work")
                        || hash.startsWith("#/work?");
                if (isHome) {
                    scrollPortalToTop();
                } else {
                    evalIn(1, "location.hash='#/';");
                    mainHandler.postDelayed(this::scrollPortalToTop, 400);
                }
            } else {
                webViews[1].loadUrl(PORTAL_URL);
            }
        } catch (Exception error) {
            try {
                webViews[1].loadUrl(PORTAL_URL);
            } catch (Exception ignored) {
            }
        }
    }

    // ---------------- 洗涤页签 ----------------

    private LinearLayout buildSectionHeader(String iconText, String title, String subtitle) {
        LinearLayout header = new LinearLayout(this);
        header.setOrientation(LinearLayout.HORIZONTAL);
        header.setGravity(Gravity.CENTER_VERTICAL);
        header.setPadding(dp(14), dp(11), dp(12), dp(11));
        header.setBackground(roundBg(Color.WHITE, 14));
        header.setClickable(true);

        TextView icon = textView(iconText, 22, Color.rgb(17, 24, 39), false);
        icon.setGravity(Gravity.CENTER);
        icon.setBackground(roundBg(Color.rgb(234, 242, 255), 11));
        header.addView(icon, new LinearLayout.LayoutParams(dp(40), dp(40)));

        LinearLayout texts = new LinearLayout(this);
        texts.setOrientation(LinearLayout.VERTICAL);
        texts.setPadding(dp(11), 0, 0, 0);
        texts.addView(textView(title, 17, Color.rgb(17, 24, 39), true));
        texts.addView(textView(subtitle, 12, Color.rgb(107, 114, 128), false),
                lpm(WRAP, WRAP, 0, 2, 0, 0));
        header.addView(texts, new LinearLayout.LayoutParams(0, WRAP, 1f));

        TextView toggle = makePillButton("收起", 12);
        toggle.setPadding(dp(10), dp(6), dp(10), dp(6));
        header.addView(toggle);
        header.setTag(toggle);
        return header;
    }

    private LinearLayout buildWashRoot() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(Color.rgb(245, 246, 248));

        LinearLayout header = new LinearLayout(this);
        header.setOrientation(LinearLayout.VERTICAL);
        header.setBackgroundColor(Color.WHITE);
        header.setPadding(dp(16), dp(12), dp(16), dp(10));
        root.addView(header, new LinearLayout.LayoutParams(MATCH, WRAP));
        header.addView(textView("洗涤", 20, Color.rgb(31, 41, 55), true));
        header.addView(textView("洗澡与洗衣", 12, Color.rgb(107, 114, 128), false),
                lpm(WRAP, WRAP, 0, 2, 0, 0));

        washScroll = new ScrollView(this);
        root.addView(washScroll, new LinearLayout.LayoutParams(MATCH, 0, 1f));

        LinearLayout body = new LinearLayout(this);
        body.setOrientation(LinearLayout.VERTICAL);
        body.setPadding(dp(12), dp(10), dp(12), dp(24));
        washScroll.addView(body, new ScrollView.LayoutParams(MATCH, WRAP));

        washTip = textView("", 12, Color.rgb(180, 83, 9), false);
        washTip.setBackgroundColor(Color.rgb(255, 247, 230));
        washTip.setPadding(dp(16), dp(8), dp(16), dp(8));
        washTip.setVisibility(View.GONE);
        body.addView(washTip, new LinearLayout.LayoutParams(MATCH, WRAP));

        // 洗澡
        LinearLayout bathHeader = buildSectionHeader("🚿", "洗澡", "乐校通 · 支付宝小程序");
        bathToggle = (TextView) bathHeader.getTag();
        bathHeader.setOnClickListener(v -> {
            bathExpanded = !bathExpanded;
            bathBody.setVisibility(bathExpanded ? View.VISIBLE : View.GONE);
            bathToggle.setText(bathExpanded ? "收起" : "展开");
        });
        body.addView(bathHeader, new LinearLayout.LayoutParams(MATCH, WRAP));

        LinearLayout bathContent = new LinearLayout(this);
        bathContent.setOrientation(LinearLayout.VERTICAL);
        bathContent.setPadding(0, dp(10), 0, 0);
        bathBody = bathContent;
        body.addView(bathBody, new LinearLayout.LayoutParams(MATCH, WRAP));

        LinearLayout bathTipCard = new LinearLayout(this);
        bathTipCard.setOrientation(LinearLayout.HORIZONTAL);
        bathTipCard.setPadding(dp(16), dp(16), dp(16), dp(16));
        bathTipCard.setBackground(roundBg(Color.WHITE, 18));
        TextView info = textView("i", 14, Color.rgb(11, 87, 208), true);
        info.setGravity(Gravity.CENTER);
        info.setBackground(roundBg(Color.rgb(227, 238, 255), 13));
        LinearLayout.LayoutParams infoLp = new LinearLayout.LayoutParams(dp(26), dp(26));
        infoLp.topMargin = dp(1);
        infoLp.rightMargin = dp(12);
        bathTipCard.addView(info, infoLp);
        TextView bathTipText = textView(
                "因乐校通没有可嵌入的公开 H5，所以无法从本应用直接获取详情信息。"
                        + "若需要乐校通服务请点击“一键打开官方入口”进入小程序。"
                        + "因乐校通微信拒绝提供端口，故本应用不提供对应跳转。",
                14, Color.rgb(75, 85, 99), false);
        bathTipText.setLineSpacing(dp(6), 1f);
        bathTipCard.addView(bathTipText, new LinearLayout.LayoutParams(0, WRAP, 1f));
        bathContent.addView(bathTipCard, new LinearLayout.LayoutParams(MATCH, WRAP));
        bathContent.addView(spacer(10));

        LinearLayout bathEntry = new LinearLayout(this);
        bathEntry.setOrientation(LinearLayout.VERTICAL);
        bathEntry.setPadding(dp(18), dp(18), dp(18), dp(18));
        bathEntry.setBackground(roundBg(Color.WHITE, 20));
        LinearLayout entryHead = new LinearLayout(this);
        entryHead.setOrientation(LinearLayout.HORIZONTAL);
        entryHead.setGravity(Gravity.CENTER_VERTICAL);
        TextView bathIcon = textView("🚿", 22, Color.rgb(17, 24, 39), false);
        bathIcon.setGravity(Gravity.CENTER);
        bathIcon.setBackground(roundBg(Color.rgb(232, 241, 255), 15));
        entryHead.addView(bathIcon, new LinearLayout.LayoutParams(dp(46), dp(46)));
        LinearLayout entryTexts = new LinearLayout(this);
        entryTexts.setOrientation(LinearLayout.VERTICAL);
        entryTexts.setPadding(dp(12), 0, 0, 0);
        entryTexts.addView(textView("一键打开官方入口", 17, Color.rgb(17, 24, 39), true));
        entryTexts.addView(textView("支付宝小程序，一键直达", 12, Color.rgb(107, 114, 128), false),
                lpm(WRAP, WRAP, 0, 3, 0, 0));
        entryHead.addView(entryTexts, new LinearLayout.LayoutParams(0, WRAP, 1f));
        bathEntry.addView(entryHead, new LinearLayout.LayoutParams(MATCH, WRAP));
        TextView bathDesc = textView(
                "登录、选设备、开阀和支付都由官方完成，本应用不读取账号、不代填、不代付。",
                13, Color.rgb(107, 114, 128), false);
        bathDesc.setLineSpacing(dp(5), 1f);
        bathEntry.addView(bathDesc, lpm(MATCH, WRAP, 0, 14, 0, 0));
        TextView bathButton = makeActionButton("打开乐校通（支付宝）", Color.rgb(11, 87, 208),
                Color.WHITE, 48, 24, () -> openWashMiniProgram(BATH_LXT_ALIPAY_URI, "乐校通"));
        bathEntry.addView(bathButton, lpm(MATCH, dp(48), 0, 14, 0, 0));
        bathContent.addView(bathEntry, new LinearLayout.LayoutParams(MATCH, WRAP));
        body.addView(spacer(10));

        // 洗衣
        LinearLayout laundryHeader = buildSectionHeader("🧺", "洗衣", "胖乖生活 · 订单与空闲机位");
        laundryToggle = (TextView) laundryHeader.getTag();
        laundryHeader.setOnClickListener(v -> {
            laundryExpanded = !laundryExpanded;
            laundryBody.setVisibility(laundryExpanded ? View.VISIBLE : View.GONE);
            laundryToggle.setText(laundryExpanded ? "收起" : "展开");
        });
        body.addView(laundryHeader, new LinearLayout.LayoutParams(MATCH, WRAP));

        LinearLayout laundryContent = new LinearLayout(this);
        laundryContent.setOrientation(LinearLayout.VERTICAL);
        laundryContent.setPadding(0, dp(10), 0, 0);
        laundryBody = laundryContent;
        body.addView(laundryBody, new LinearLayout.LayoutParams(MATCH, WRAP));

        TextView miniButton = makeActionButton("打开胖乖生活官方小程序", Color.rgb(11, 87, 208),
                Color.WHITE, 42, 10, () -> openWashMiniProgram(PANGHUAI_ALIPAY_URI, "胖乖生活"));
        laundryContent.addView(miniButton, new LinearLayout.LayoutParams(MATCH, dp(42)));
        laundryContent.addView(spacer(10));

        // 各区域空闲机位
        LinearLayout board = new LinearLayout(this);
        board.setOrientation(LinearLayout.VERTICAL);
        board.setBackground(roundBg(Color.WHITE, 14));
        LinearLayout boardHead = new LinearLayout(this);
        boardHead.setOrientation(LinearLayout.HORIZONTAL);
        boardHead.setGravity(Gravity.CENTER_VERTICAL);
        boardHead.setPadding(dp(16), dp(10), dp(12), dp(10));
        LinearLayout boardTitleBox = new LinearLayout(this);
        boardTitleBox.setOrientation(LinearLayout.VERTICAL);
        boardTitleBox.addView(textView("各区域空闲机位", 15, Color.rgb(31, 41, 55), true));
        machineSummary = textView(LAUNDRY_STORE_NAME + " · 按 A/B/C/D/E 区查看空闲机位",
                12, Color.rgb(107, 114, 128), false);
        machineSummary.setMaxLines(1);
        machineSummary.setEllipsize(TextUtils.TruncateAt.END);
        boardTitleBox.addView(machineSummary, lpm(WRAP, WRAP, 0, 2, 0, 0));
        boardHead.addView(boardTitleBox, new LinearLayout.LayoutParams(0, WRAP, 1f));
        machineBoardToggle = makePillButton("展开", 12);
        machineBoardToggle.setPadding(dp(12), dp(5), dp(12), dp(5));
        machineBoardToggle.setOnClickListener(v -> toggleMachineBoard());
        boardHead.addView(machineBoardToggle);
        board.addView(boardHead, new LinearLayout.LayoutParams(MATCH, WRAP));

        machineBoardBody = new LinearLayout(this);
        machineBoardBody.setOrientation(LinearLayout.VERTICAL);
        machineBoardBody.setVisibility(View.GONE);
        board.addView(machineBoardBody, new LinearLayout.LayoutParams(MATCH, WRAP));
        laundryContent.addView(board, new LinearLayout.LayoutParams(MATCH, WRAP));
        laundryContent.addView(spacer(10));

        LinearLayout nowHead = new LinearLayout(this);
        nowHead.setBackgroundColor(Color.WHITE);
        nowHead.setPadding(dp(16), dp(10), dp(16), dp(8));
        nowHead.addView(textView("正在进行", 15, Color.rgb(31, 41, 55), true));
        laundryContent.addView(nowHead, new LinearLayout.LayoutParams(MATCH, WRAP));

        laundryContent.addView(webViews[3], new LinearLayout.LayoutParams(MATCH, dp(540)));
        laundryContent.addView(spacer(10));

        TextView changeButton = makeActionButton("更换胖乖账号", Color.rgb(237, 243, 255),
                Color.rgb(11, 87, 208), 36, 10, this::confirmChangeLaundryAccount);
        laundryContent.addView(changeButton, new LinearLayout.LayoutParams(MATCH, dp(36)));

        return root;
    }

    private void openWashMiniProgram(String uri, String appName) {
        try {
            startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(uri)));
            setWashTip("");
        } catch (Exception error) {
            setWashTip("未能打开" + appName + "，请确认已安装支付宝，或在支付宝里搜索“"
                    + appName + "”小程序。");
        }
    }

    private void setWashTip(String text) {
        if (washTip == null) {
            return;
        }
        if (text == null || text.isEmpty()) {
            washTip.setVisibility(View.GONE);
        } else {
            washTip.setText(text);
            washTip.setVisibility(View.VISIBLE);
        }
    }

    private void resetWashTab() {
        if (washScroll != null) {
            washScroll.scrollTo(0, 0);
        }
        setWashTip("");
        try {
            webViews[3].loadUrl(LAUNDRY_URL);
        } catch (Exception ignored) {
        }
        if (machineBoardExpanded) {
            loadMachineBoard(true);
        }
    }

    private void confirmChangeLaundryAccount() {
        new AlertDialog.Builder(this)
                .setTitle("更换胖乖账号")
                .setMessage("将退出当前账号并打开胖乖登录页，订单数据不会删除。")
                .setNegativeButton("取消", null)
                .setPositiveButton("更换账号", (dialog, which) -> clearLaundryAccountAndLogin())
                .show();
    }

    private void clearLaundryAccountAndLogin() {
        setWashTip("");
        if (laundryBridge != null) {
            laundryBridge.cancelAll();
        }
        try {
            if (laundryClearScript != null && !laundryClearScript.isEmpty()) {
                webViews[3].evaluateJavascript(laundryClearScript, value -> {
                    try {
                        webViews[3].clearHistory();
                    } catch (Exception ignored) {
                    }
                    webViews[3].loadUrl(LAUNDRY_LOGIN_URL);
                });
            } else {
                webViews[3].clearHistory();
                webViews[3].loadUrl(LAUNDRY_LOGIN_URL);
            }
        } catch (Exception ignored) {
        }
    }

    private void toggleMachineBoard() {
        machineBoardExpanded = !machineBoardExpanded;
        machineBoardBody.setVisibility(machineBoardExpanded ? View.VISIBLE : View.GONE);
        machineBoardToggle.setText(machineBoardExpanded ? "收起" : "展开");
        if (machineBoardExpanded) {
            loadMachineBoard(true);
        }
    }

    private JSONObject selectedMachineType() {
        for (int i = 0; i < machineTypes.length(); i++) {
            JSONObject type = machineTypes.optJSONObject(i);
            if (type != null && selectedMachineTypeId.equals(type.optString("id", ""))) {
                return type;
            }
        }
        return null;
    }

    private String machineSummary() {
        if (machineTypes.length() == 0) {
            return LAUNDRY_STORE_NAME + " · 按 A/B/C/D/E 区查看空闲机位";
        }
        List<String> parts = new ArrayList<>();
        for (int i = 0; i < machineTypes.length(); i++) {
            JSONObject type = machineTypes.optJSONObject(i);
            if (type != null) {
                parts.add(type.optString("name", "") + " " + type.optInt("idle", 0) + "台");
            }
        }
        return LAUNDRY_STORE_NAME + " · " + TextUtils.join(" · ", parts);
    }

    private void ensureSelectedMachineArea() {
        if ("全部".equals(selectedMachineArea)) {
            return;
        }
        for (int i = 0; i < machineGroups.length(); i++) {
            JSONObject group = machineGroups.optJSONObject(i);
            if (group != null && selectedMachineArea.equals(group.optString("area", ""))) {
                return;
            }
        }
        selectedMachineArea = "全部";
    }

    private void loadMachineBoard(boolean refreshTypes) {
        if (machineBoardLoading) {
            return;
        }
        machineBoardLoading = true;
        machineBoardError = "";
        renderMachineBoard();
        final boolean refresh = refreshTypes || machineTypes.length() == 0;
        new Thread(() -> {
            try {
                final JSONArray types = refresh ? fetchMachineTypes() : machineTypes;
                String selected = selectedMachineTypeId;
                boolean exists = false;
                for (int i = 0; i < types.length(); i++) {
                    JSONObject type = types.optJSONObject(i);
                    if (type != null && selected.equals(type.optString("id", ""))) {
                        exists = true;
                        break;
                    }
                }
                if (!exists && types.length() > 0) {
                    JSONObject first = types.optJSONObject(0);
                    selected = first == null ? "" : first.optString("id", "");
                }
                final String selectedId = selected;
                final JSONArray groups = selectedId.isEmpty()
                        ? new JSONArray()
                        : fetchMachinesForType(LAUNDRY_STORE_ID, selectedId);
                runOnUiThread(() -> {
                    machineTypes = types;
                    selectedMachineTypeId = selectedId;
                    machineGroups = groups;
                    machineBoardLoading = false;
                    machineBoardError = "";
                    ensureSelectedMachineArea();
                    renderMachineBoard();
                });
            } catch (Exception error) {
                runOnUiThread(() -> {
                    machineBoardLoading = false;
                    machineBoardError = "机器状态加载失败，请检查网络后重试。";
                    machineGroups = new JSONArray();
                    renderMachineBoard();
                });
            }
        }).start();
    }

    private void selectMachineType(String typeId) {
        if (machineBoardLoading || typeId == null || typeId.equals(selectedMachineTypeId)) {
            return;
        }
        selectedMachineTypeId = typeId;
        selectedMachineArea = "全部";
        machineBoardLoading = true;
        machineBoardError = "";
        renderMachineBoard();
        new Thread(() -> {
            try {
                final JSONArray groups = fetchMachinesForType(LAUNDRY_STORE_ID, typeId);
                runOnUiThread(() -> {
                    machineGroups = groups;
                    machineBoardLoading = false;
                    ensureSelectedMachineArea();
                    renderMachineBoard();
                });
            } catch (Exception error) {
                runOnUiThread(() -> {
                    machineBoardLoading = false;
                    machineBoardError = "机器状态加载失败，请检查网络后重试。";
                    machineGroups = new JSONArray();
                    renderMachineBoard();
                });
            }
        }).start();
    }

    private void allowParentScrollAtEdges(View child) {
        final float[] lastY = {0f};
        child.setOnTouchListener((view, event) -> {
            switch (event.getActionMasked()) {
                case MotionEvent.ACTION_DOWN:
                    lastY[0] = event.getY();
                    if (view.getParent() != null) {
                        view.getParent().requestDisallowInterceptTouchEvent(true);
                    }
                    break;
                case MotionEvent.ACTION_MOVE: {
                    float dy = event.getY() - lastY[0];
                    lastY[0] = event.getY();
                    boolean atTop = !view.canScrollVertically(-1);
                    boolean atBottom = !view.canScrollVertically(1);
                    boolean pullingDown = dy > 0;
                    if (view.getParent() != null) {
                        view.getParent().requestDisallowInterceptTouchEvent(
                                !((pullingDown && atTop) || (!pullingDown && atBottom)));
                    }
                    break;
                }
                case MotionEvent.ACTION_UP:
                case MotionEvent.ACTION_CANCEL:
                    if (view.getParent() != null) {
                        view.getParent().requestDisallowInterceptTouchEvent(false);
                    }
                    break;
                default:
                    break;
            }
            return false;
        });
    }

    private void renderMachineBoard() {
        if (machineBoardBody == null) {
            return;
        }
        machineBoardBody.removeAllViews();
        machineSummary.setText(machineSummary());
        if (machineBoardLoading) {
            TextView loading = textView("正在读取机位...", 12, Color.rgb(107, 114, 128), false);
            loading.setGravity(Gravity.CENTER);
            machineBoardBody.addView(loading, centeredParams(16, 16));
            return;
        }
        if (!machineBoardError.isEmpty()) {
            LinearLayout box = new LinearLayout(this);
            box.setOrientation(LinearLayout.VERTICAL);
            box.setGravity(Gravity.CENTER_HORIZONTAL);
            box.setPadding(dp(16), dp(16), dp(16), dp(16));
            box.addView(textView(machineBoardError, 12, Color.rgb(180, 83, 9), false));
            TextView retry = makePillButton("重试", 12);
            retry.setOnClickListener(v -> loadMachineBoard(true));
            box.addView(retry, lpm(WRAP, WRAP, 0, 8, 0, 0));
            machineBoardBody.addView(box, new LinearLayout.LayoutParams(MATCH, WRAP));
            return;
        }
        if (machineTypes.length() == 0) {
            TextView empty = textView("当前没有可用的机型", 12, Color.rgb(107, 114, 128), false);
            empty.setGravity(Gravity.CENTER);
            machineBoardBody.addView(empty, centeredParams(16, 16));
            return;
        }

        HorizontalScrollView typeScroll = new HorizontalScrollView(this);
        typeScroll.setHorizontalScrollBarEnabled(false);
        LinearLayout typeRow = new LinearLayout(this);
        typeRow.setOrientation(LinearLayout.HORIZONTAL);
        typeRow.setPadding(dp(16), dp(8), dp(16), dp(8));
        for (int i = 0; i < machineTypes.length(); i++) {
            final JSONObject type = machineTypes.optJSONObject(i);
            if (type == null) {
                continue;
            }
            final String typeId = type.optString("id", "");
            boolean selected = typeId.equals(selectedMachineTypeId);
            LinearLayout chip = new LinearLayout(this);
            chip.setOrientation(LinearLayout.VERTICAL);
            chip.setGravity(Gravity.CENTER);
            chip.setPadding(dp(12), dp(6), dp(12), dp(6));
            chip.setBackground(roundBg(selected ? Color.rgb(11, 87, 208)
                    : Color.rgb(242, 244, 247), 8));
            chip.setClickable(true);
            chip.addView(textView(type.optString("name", ""), 13,
                    selected ? Color.WHITE : Color.rgb(31, 41, 55), true));
            chip.addView(textView("空闲" + type.optInt("idle", 0) + " · 使用中"
                            + type.optInt("working", 0), 10,
                    selected ? Color.rgb(232, 240, 255) : Color.rgb(107, 114, 128), false));
            chip.setOnClickListener(v -> selectMachineType(typeId));
            typeRow.addView(chip, lpm(WRAP, WRAP, 0, 0, 8, 0));
        }
        typeScroll.addView(typeRow);
        machineBoardBody.addView(typeScroll, new LinearLayout.LayoutParams(MATCH, WRAP));

        JSONObject selectedType = selectedMachineType();
        String typeName = selectedType == null ? "" : selectedType.optString("name", "");
        int idle = selectedType == null ? 0 : selectedType.optInt("idle", 0);
        int working = selectedType == null ? 0 : selectedType.optInt("working", 0);
        machineCurrentLine = textView("当前类型：" + typeName + "　空闲 " + idle
                + " 台 · 使用中 " + working + " 台", 12, Color.rgb(75, 85, 99), false);
        machineBoardBody.addView(machineCurrentLine, lpm(MATCH, WRAP, 16, 0, 16, 6));

        HorizontalScrollView areaScroll = new HorizontalScrollView(this);
        areaScroll.setHorizontalScrollBarEnabled(false);
        LinearLayout areaRow = new LinearLayout(this);
        areaRow.setOrientation(LinearLayout.HORIZONTAL);
        areaRow.setGravity(Gravity.CENTER_VERTICAL);
        areaRow.setPadding(dp(16), 0, dp(16), dp(8));
        TextView areaLabel = textView("按区：", 12, Color.rgb(107, 114, 128), false);
        areaLabel.setPadding(0, dp(5), dp(4), dp(5));
        areaRow.addView(areaLabel);
        List<String> areas = new ArrayList<>();
        areas.add("全部");
        for (int i = 0; i < machineGroups.length(); i++) {
            JSONObject group = machineGroups.optJSONObject(i);
            if (group != null) {
                areas.add(group.optString("area", ""));
            }
        }
        for (String area : areas) {
            final String areaName = area;
            boolean selected = areaName.equals(selectedMachineArea);
            TextView chip = textView(areaName, 12,
                    selected ? Color.rgb(11, 87, 208) : Color.rgb(75, 85, 99), false);
            chip.setPadding(dp(10), dp(5), dp(10), dp(5));
            chip.setBackground(roundBg(selected ? Color.rgb(237, 243, 255)
                    : Color.rgb(242, 244, 247), 12));
            chip.setClickable(true);
            chip.setOnClickListener(v -> {
                selectedMachineArea = areaName;
                renderMachineBoard();
            });
            areaRow.addView(chip, lpm(WRAP, WRAP, 0, 0, 6, 0));
        }
        areaScroll.addView(areaRow);
        machineBoardBody.addView(areaScroll, new LinearLayout.LayoutParams(MATCH, WRAP));

        List<JSONObject> visible = new ArrayList<>();
        for (int i = 0; i < machineGroups.length(); i++) {
            JSONObject group = machineGroups.optJSONObject(i);
            if (group == null) {
                continue;
            }
            if ("全部".equals(selectedMachineArea)
                    || selectedMachineArea.equals(group.optString("area", ""))) {
                visible.add(group);
            }
        }
        if (visible.isEmpty()) {
            String text = "全部".equals(selectedMachineArea) ? "当前没有空闲机器" : "当前区域没有空闲机器";
            machineBoardBody.addView(textView(text, 12, Color.rgb(107, 114, 128), false),
                    lpm(MATCH, WRAP, 16, 12, 16, 12));
        } else {
            ScrollView listScroll = new ScrollView(this);
            allowParentScrollAtEdges(listScroll);
            LinearLayout list = new LinearLayout(this);
            list.setOrientation(LinearLayout.VERTICAL);
            list.setPadding(dp(16), 0, dp(16), 0);
            for (JSONObject group : visible) {
                JSONArray machines = group.optJSONArray("machines");
                LinearLayout areaBox = new LinearLayout(this);
                areaBox.setOrientation(LinearLayout.VERTICAL);
                LinearLayout areaHead = new LinearLayout(this);
                areaHead.setOrientation(LinearLayout.HORIZONTAL);
                areaHead.addView(textView(group.optString("area", ""), 13,
                        Color.rgb(31, 41, 55), true), new LinearLayout.LayoutParams(0, WRAP, 1f));
                areaHead.addView(textView((machines == null ? 0 : machines.length()) + " 台空闲",
                        11, Color.rgb(22, 163, 74), false));
                areaBox.addView(areaHead, new LinearLayout.LayoutParams(MATCH, WRAP));
                if (machines != null) {
                    for (int j = 0; j < machines.length(); j++) {
                        JSONObject machine = machines.optJSONObject(j);
                        if (machine == null) {
                            continue;
                        }
                        LinearLayout row = new LinearLayout(this);
                        row.setOrientation(LinearLayout.HORIZONTAL);
                        row.setPadding(0, dp(4), 0, dp(4));
                        row.addView(textView(machine.optString("name", ""), 12,
                                Color.rgb(55, 65, 81), false), new LinearLayout.LayoutParams(0, WRAP, 1f));
                        row.addView(textView("空闲", 11, Color.rgb(22, 163, 74), false));
                        areaBox.addView(row, new LinearLayout.LayoutParams(MATCH, WRAP));
                    }
                }
                list.addView(areaBox, lpm(MATCH, WRAP, 0, 0, 0, 10));
            }
            listScroll.addView(list);
            machineBoardBody.addView(listScroll, new LinearLayout.LayoutParams(MATCH, dp(230)));
        }

        LinearLayout foot = new LinearLayout(this);
        foot.setOrientation(LinearLayout.HORIZONTAL);
        foot.setGravity(Gravity.CENTER_VERTICAL);
        foot.setPadding(dp(16), dp(6), dp(16), dp(10));
        foot.addView(textView("仅列出空闲机位；使用中机器不逐台显示，逐台状态请到官方小程序门店详情查看。",
                11, Color.rgb(156, 163, 175), false), new LinearLayout.LayoutParams(0, WRAP, 1f));
        TextView refresh = makePillButton("刷新", 11);
        refresh.setPadding(dp(10), dp(5), dp(10), dp(5));
        refresh.setOnClickListener(v -> loadMachineBoard(true));
        foot.addView(refresh, lpm(WRAP, WRAP, 8, 0, 0, 0));
        machineBoardBody.addView(foot, new LinearLayout.LayoutParams(MATCH, WRAP));
    }

    @SuppressLint("SetJavaScriptEnabled")
    private WebView createWebView(int index) {
        WebView view = new NestedScrollWebView(this);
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
        settings.setSupportMultipleWindows(index == 1);
        settings.setJavaScriptCanOpenWindowsAutomatically(index == 1);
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
            laundryBridge = new LaundryBridge();
            view.addJavascriptInterface(laundryBridge, "campusLaundry");
        }
        view.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView webView,
                                                    WebResourceRequest request) {
                if (index != 1 || request == null || !request.isForMainFrame()) {
                    return false;
                }
                String requestUrl = request.getUrl().toString();
                Log.i("NXXSJHB", "portal nav: " + requestUrl + " appasReady=" + appasReady
                        + " pending=" + pendingServiceUrl);
                String mappedUrl = mapApaasToAppas(requestUrl);
                String targetUrl = upgradeInsecureEhallUrl(
                        mappedUrl.isEmpty() ? requestUrl : mappedUrl);
                // 门户页签统一使用桌面 UA（与鸿蒙端一致：整个门户按 PC 端定向，
                // 认证页也用电脑版，UI 适配只靠注入的 CSS/适屏脚本）。
                // 之前给认证页强套手机 UA 会把 CAS 会话建成“手机端”，jwapp 服务会以 403 拒绝提供服务。
                String wantedUa = PORTAL_DESKTOP_UA;
                boolean uaChanged = !wantedUa.equals(webView.getSettings().getUserAgentString());
                if (uaChanged) {
                    webView.getSettings().setUserAgentString(wantedUa);
                }
                if (!appasReady && pendingServiceUrl.isEmpty()
                        && isAppasTargetUrl(targetUrl)) {
                    pendingServiceUrl = targetUrl;
                    webView.loadUrl(APPAS_HOME_URL);
                    return true;
                }
                if (uaChanged || !mappedUrl.isEmpty() || !targetUrl.equals(requestUrl)) {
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
                    Log.i("NXXSJHB", "portal page start: " + url);
                    if (portalLoadFailed) {
                        portalLoadFailed = false;
                        if (portalErrorView != null) {
                            portalErrorView.setVisibility(View.GONE);
                        }
                    }
                    onAuthPage = url != null && url.contains("authserver.njxzc.edu.cn");
                    updatePortalHeader();
                    if (onAuthPage) {
                        appasReady = false;
                        sawAuthPage = true;
                        jwappWarmupStarted = false;
                    }
                    // 整个门户页签（包括认证页）都用桌面 UA，兜底保持一致
                    if (!PORTAL_DESKTOP_UA.equals(webView.getSettings().getUserAgentString())) {
                        webView.getSettings().setUserAgentString(PORTAL_DESKTOP_UA);
                        webView.post(webView::reload);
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
                if (index == 1) {
                    Log.i("NXXSJHB", "portal page finish: " + url);
                    onAuthPage = url != null && url.contains("authserver.njxzc.edu.cn");
                    updatePortalHeader();
                    if (onAuthPage) {
                        webView.evaluateJavascript(REMEMBER_ME_SCRIPT, null);
                    } else {
                        if (portalFitScript != null && !portalFitScript.isEmpty()) {
                            webView.evaluateJavascript(portalFitScript, null);
                        }
                        if (portalFrameFitScript != null && !portalFrameFitScript.isEmpty()) {
                            webView.evaluateJavascript(portalFrameFitScript, null);
                        }
                        if (serviceFitScript != null && !serviceFitScript.isEmpty()) {
                            webView.evaluateJavascript(serviceFitScript, null);
                        }
                        if (jwappFitScript != null && !jwappFitScript.isEmpty()) {
                            webView.evaluateJavascript(jwappFitScript, null);
                        }
                        // 登录后（或工作台加载时）用原生 HTTP 预热 jwapp 会话，写入 _WEU；
                        // 不经过 WebView、不跟随到 authserver，避免消耗/破坏 CAS 登录态。
                        if (url != null && url.contains("/xsnew/index.html")) {
                            warmupJwappNatively();
                        }
                    }
                    // 主动落盘 Cookie，避免切后台/被杀后登录态丢失导致点服务重新登录
                    try {
                        saveSessionCookieSnapshot();
                        CookieManager.getInstance().flush();
                    } catch (Exception ignored) {
                    }
                    if (!pendingServiceUrl.isEmpty()) {
                        waitForAppasLogin(0, webView);
                    }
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
                    // -3 是 ERR_ABORTED：页面正常换页时会取消旧请求，不应显示为加载失败
                    if (error != null && error.getErrorCode() == -3) {
                        return;
                    }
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
            public boolean onCreateWindow(WebView webView, boolean isDialog,
                                          boolean isUserGesture, android.os.Message resultMsg) {
                if (index != 1) {
                    return false;
                }
                // 门户服务的 target=_blank / window.open 链接在当前 WebView 中打开（与鸿蒙 onWindowNew 一致）
                WebView temp = new WebView(MainActivity.this);
                temp.setWebViewClient(new WebViewClient() {
                    @Override
                    public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                        if (request != null && request.getUrl() != null) {
                            try {
                                webViews[1].loadUrl(request.getUrl().toString());
                            } catch (Exception ignored) {
                            }
                        }
                        return true;
                    }
                });
                WebView.WebViewTransport transport = (WebView.WebViewTransport) resultMsg.obj;
                transport.setWebView(temp);
                resultMsg.sendToTarget();
                return true;
            }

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
        String stamp = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.CHINA).format(new Date());
        String stamped = stamp + " " + (line == null ? "" : line.replace("\n", "\n" + stamp + " "));
        synchronized (consoleLog) {
            consoleLog.append(stamped).append('\n');
            if (consoleLog.length() > MAX_LOG_CHARS) {
                int cut = consoleLog.indexOf("\n", consoleLog.length() - MAX_LOG_CHARS);
                if (cut < 0) {
                    cut = consoleLog.length() - MAX_LOG_CHARS;
                }
                consoleLog.delete(0, cut + 1);
            }
        }
    }

    private String generateLogFileJson() throws Exception {
        long now = System.currentTimeMillis();
        long cutoff = now - LOG_WINDOW_MS;
        SimpleDateFormat stampFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.CHINA);
        List<String> lines = new ArrayList<>();
        synchronized (consoleLog) {
            String snapshot = consoleLog.toString();
            int start = 0;
            while (start < snapshot.length()) {
                int end = snapshot.indexOf('\n', start);
                if (end < 0) {
                    end = snapshot.length();
                }
                String line = snapshot.substring(start, end);
                start = end + 1;
                if (line.isEmpty()) {
                    continue;
                }
                boolean recent = true;
                if (line.length() >= 19) {
                    try {
                        Date date = stampFormat.parse(line.substring(0, 19));
                        if (date != null && date.getTime() < cutoff) {
                            recent = false;
                        }
                    } catch (Exception ignored) {
                    }
                }
                if (recent) {
                    lines.add(line);
                }
            }
        }

        StringBuilder body = new StringBuilder();
        body.append("南晓学生聚合办 应用日志\n");
        body.append("生成时间：").append(stampFormat.format(new Date(now))).append('\n');
        body.append("应用版本：").append(appVersionText()).append(" (").append(appVersionCode()).append(")\n");
        body.append("应用包名：").append(getPackageName()).append('\n');
        body.append("设备：").append(Build.MANUFACTURER).append(' ').append(Build.MODEL).append('\n');
        body.append("系统：Android ").append(Build.VERSION.RELEASE).append('\n');
        body.append("API 级别：").append(Build.VERSION.SDK_INT).append('\n');
        body.append("日志范围：最近 6 小时\n");
        body.append("运行日志条数：").append(lines.size()).append('\n');
        body.append("当前页签：").append(TAB_LABELS[currentTab]).append('\n');
        for (int i = 0; i < webViews.length; i++) {
            String url = webViews[i].getUrl();
            if (url != null && !url.isEmpty()) {
                body.append("页面[").append(TAB_LABELS[i]).append("]：").append(url).append('\n');
            }
        }
        body.append("----------------------------------------\n");
        for (String line : lines) {
            body.append(line).append('\n');
        }
        body.append("\n注意：日志可能包含访问地址等排查信息，请谨慎分享。\n");

        File dir = new File(getCacheDir(), "app-logs");
        if (!dir.exists() && !dir.mkdirs()) {
            throw new IOException("无法创建日志目录");
        }
        File[] old = dir.listFiles();
        if (old != null) {
            for (File file : old) {
                if (file.getName().startsWith("nanxiao-app-log-")) {
                    file.delete();
                }
            }
        }
        String fileStamp = new SimpleDateFormat("yyyyMMdd-HHmmss", Locale.CHINA).format(new Date(now));
        String fileName = "nanxiao-app-log-" + fileStamp + ".txt";
        File file = new File(dir, fileName);
        try (FileOutputStream output = new FileOutputStream(file)) {
            output.write(body.toString().getBytes(StandardCharsets.UTF_8));
        }
        pendingLogFile = file;
        pendingLogFileName = fileName;
        JSONObject info = new JSONObject();
        info.put("fileName", fileName);
        info.put("sizeText", formatBytes(file.length()));
        info.put("count", lines.size());
        return info.toString();
    }

    private String appVersionCode() {
        try {
            PackageManager manager = getPackageManager();
            android.content.pm.PackageInfo info = manager.getPackageInfo(getPackageName(), 0);
            long code = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P
                    ? info.getLongVersionCode() : info.versionCode;
            return String.valueOf(code);
        } catch (Exception error) {
            return "";
        }
    }

    private String formatBytes(long bytes) {
        if (bytes < 1024) {
            return bytes + " B";
        }
        if (bytes < 1024L * 1024L) {
            return String.format(Locale.CHINA, "%.1f KB", bytes / 1024.0);
        }
        return String.format(Locale.CHINA, "%.2f MB", bytes / 1024.0 / 1024.0);
    }

    private void notifyMyPage(String script) {
        mainHandler.post(() -> {
            try {
                webViews[5].evaluateJavascript(script, null);
            } catch (Exception ignored) {
            }
        });
    }

    private void shareLogInternal() {
        if (pendingLogFile == null || !pendingLogFile.exists()) {
            return;
        }
        try {
            Uri uri = LogFileProvider.uriForFile(this, pendingLogFile);
            Intent share = new Intent(Intent.ACTION_SEND);
            share.setType("text/plain");
            share.putExtra(Intent.EXTRA_SUBJECT, "南晓学生聚合办应用日志");
            share.putExtra(Intent.EXTRA_TEXT, "南晓学生聚合办应用日志");
            share.putExtra(Intent.EXTRA_STREAM, uri);
            share.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            Intent chooser = Intent.createChooser(share, "分享应用日志");
            chooser.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            deleteLogOnResume = true;
            startActivity(chooser);
        } catch (Exception error) {
            deleteLogOnResume = false;
            notifyMyPage("window.onLogMessage && window.onLogMessage('无法打开系统分享面板，请稍后重试。',false)");
        }
    }

    private void exportLogInternal() {
        if (pendingLogFile == null || !pendingLogFile.exists() || logExportInFlight) {
            return;
        }
        logExportInFlight = true;
        Intent intent = new Intent(Intent.ACTION_CREATE_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType("text/plain");
        intent.putExtra(Intent.EXTRA_TITLE, pendingLogFileName);
        try {
            startActivityForResult(intent, REQ_EXPORT_LOG);
        } catch (Exception error) {
            logExportInFlight = false;
            notifyMyPage("window.onLogMessage && window.onLogMessage('导出失败，请重试。',false)");
        }
    }

    private void clearLogCacheAndNotify(String message) {
        clearLogCache();
        notifyMyPage("window.onLogCleared && window.onLogCleared(" + JSONObject.quote(message) + ")");
    }

    private void clearLogCache() {
        File dir = new File(getCacheDir(), "app-logs");
        File[] files = dir.listFiles();
        if (files != null) {
            for (File file : files) {
                file.delete();
            }
        }
        dir.delete();
        pendingLogFile = null;
        pendingLogFileName = "";
        synchronized (consoleLog) {
            consoleLog.setLength(0);
        }
    }

    /**
     * 保存学校 CAS/eHall 的会话 Cookie，避免 WebView 进程重启后会话 Cookie 丢失。
     * CASTGC 是一次性票据，不能落盘，否则会把本来有效的 ehall 会话踢回登录页。
     */
    private void saveSessionCookieSnapshot() {
        try {
            CookieManager manager = CookieManager.getInstance();
            JSONArray records = new JSONArray();
            Set<String> seen = new HashSet<>();
            for (String[] group : COOKIE_GROUPS) {
                String raw = manager.getCookie(group[0]);
                if (raw == null || raw.isEmpty()) {
                    continue;
                }
                for (String part : raw.split("; ")) {
                    String pair = part.trim();
                    if (pair.isEmpty() || seen.contains(pair)) {
                        continue;
                    }
                    int equal = pair.indexOf('=');
                    String name = equal >= 0 ? pair.substring(0, equal) : pair;
                    String value = equal >= 0 ? pair.substring(equal + 1) : "";
                    if (name.isEmpty() || "CASTGC".equals(name)) {
                        continue;
                    }
                    seen.add(pair);
                    JSONObject record = new JSONObject();
                    record.put("name", name);
                    record.put("value", value);
                    record.put("url", group[0]);
                    record.put("path", group[1]);
                    records.put(record);
                }
            }
            JSONObject snapshot = new JSONObject();
            snapshot.put("savedAt", System.currentTimeMillis());
            snapshot.put("records", records);
            getSharedPreferences("session_cookie_vault", MODE_PRIVATE).edit()
                    .putString("snapshot_v1", snapshot.toString()).apply();
        } catch (Exception ignored) {
        }
    }

    private void restoreSessionCookieSnapshot() {
        try {
            CookieManager manager = CookieManager.getInstance();
            // 与鸿蒙版一致：CASTGC 换过一次票后即失效，旧 TGT 会把有效的 ehall 会话踢回登录页
            clearCastgc(manager);
            String raw = getSharedPreferences("session_cookie_vault", MODE_PRIVATE)
                    .getString("snapshot_v1", "");
            if (raw.isEmpty()) {
                return;
            }
            JSONObject snapshot = new JSONObject(raw);
            long savedAt = snapshot.optLong("savedAt", 0L);
            if (savedAt <= 0L || System.currentTimeMillis() - savedAt > SNAPSHOT_MAX_AGE_MS) {
                return;
            }
            JSONArray records = snapshot.optJSONArray("records");
            int restored = 0;
            if (records != null) {
                for (int i = 0; i < records.length(); i++) {
                    JSONObject record = records.optJSONObject(i);
                    if (record == null) {
                        continue;
                    }
                    String name = record.optString("name", "");
                    String value = record.optString("value", "");
                    String url = record.optString("url", "");
                    String path = record.optString("path", "");
                    if (name.isEmpty() || value.isEmpty() || url.isEmpty() || path.isEmpty()
                            || "CASTGC".equals(name)) {
                        continue;
                    }
                    String cookie = name + "=" + value + "; Max-Age=" + COOKIE_MAX_AGE_SECONDS
                            + "; Path=" + path + (url.startsWith("https://") ? "; Secure" : "");
                    manager.setCookie(url, cookie);
                    restored++;
                }
            }
            clearCastgc(manager);
            if (restored > 0) {
                manager.flush();
            }
        } catch (Exception ignored) {
        }
    }

    private void clearCastgc(CookieManager manager) {
        try {
            manager.setCookie("https://authserver.njxzc.edu.cn/authserver/login",
                    "CASTGC=; Max-Age=0; Path=/authserver; Secure");
            manager.setCookie("https://authserver.njxzc.edu.cn/",
                    "CASTGC=; Max-Age=0; Path=/authserver; Secure");
        } catch (Exception ignored) {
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

    // 点击底部页签：除了切换页签，还把对应板块重置到首页/顶部（与鸿蒙版一致）
    private void onTabClicked(int index) {
        resetTab(index);
        selectTab(index);
    }

    private void resetTab(int index) {
        switch (index) {
            case 0:
                evalIn(0, "(function(){try{closeEditor();goToday();window.scrollTo(0,0);}catch(e){}})()");
                break;
            case 1:
                resetPortalTab();
                break;
            case 2: {
                String url = webViews[2].getUrl();
                if (url != null && url.contains("/xsxk/profile/index.html")) {
                    evalIn(2, "window.scrollTo(0,0);");
                } else {
                    webViews[2].loadUrl(XSXK_URL);
                }
                break;
            }
            case 3:
                resetWashTab();
                break;
            case 4:
                evalIn(4, "window.scrollTo(0,0);");
                break;
            case 5:
                evalIn(5, "window.scrollTo(0,0);");
                break;
            default:
                break;
        }
    }

    private void selectTab(int index) {
        currentTab = index;
        for (int i = 0; i < webViews.length; i++) {
            boolean selected = i == index;
            View root = tabRoots[i] != null ? tabRoots[i] : webViews[i];
            root.setVisibility(selected ? View.VISIBLE : View.GONE);
            tabViews[i].setTextColor(selected ? Color.parseColor("#0B57D0") : Color.parseColor("#6B7280"));
            tabViews[i].setTypeface(
                    selected ? Typeface.create("sans-serif-medium", Typeface.NORMAL)
                            : Typeface.create("sans-serif", Typeface.NORMAL));
            tabIndicators[i].setVisibility(selected ? View.VISIBLE : View.INVISIBLE);
        }
        if (portalErrorView != null) {
            portalErrorView.setVisibility(index == 1 && portalLoadFailed ? View.VISIBLE : View.GONE);
        }
        updatePortalHeader();
    }

    @Override
    public void onBackPressed() {
        if (currentTab == 1) {
            String currentUrl = webViews[1].getUrl();
            if (currentUrl != null) {
                String hash = "";
                int hashIndex = currentUrl.indexOf('#');
                if (hashIndex >= 0) {
                    hash = currentUrl.substring(hashIndex);
                }
                boolean isPortalHome = currentUrl.contains("/xsnew/index.html")
                        && (hash.isEmpty() || hash.equals("#/") || hash.equals("#/work")
                        || hash.startsWith("#/work?"));
                if (!isPortalHome) {
                    if (webViews[1].canGoBack()) {
                        webViews[1].goBack();
                        return;
                    }
                    if (currentUrl.contains("/xsnew/index.html")) {
                        evalIn(1, "location.hash='#/';");
                        return;
                    }
                }
            }
        }
        WebView view = webViews[currentTab];
        if (view.canGoBack()) {
            view.goBack();
        } else {
            super.onBackPressed();
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (deleteLogOnResume) {
            deleteLogOnResume = false;
            clearLogCacheAndNotify("分享面板已关闭，应用内日志缓存已清理。");
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode == REQ_EXPORT_LOG) {
            logExportInFlight = false;
            if (resultCode == RESULT_OK && data != null && data.getData() != null
                    && pendingLogFile != null && pendingLogFile.exists()) {
                try (InputStream input = new FileInputStream(pendingLogFile);
                     OutputStream output = getContentResolver().openOutputStream(data.getData())) {
                    if (output == null) {
                        throw new IOException("无法写入导出文件");
                    }
                    byte[] buffer = new byte[8192];
                    int count;
                    while ((count = input.read(buffer)) > 0) {
                        output.write(buffer, 0, count);
                    }
                    output.flush();
                    clearLogCacheAndNotify("已导出到所选文件，应用内日志缓存已清理。");
                } catch (Exception error) {
                    notifyMyPage("window.onLogMessage && window.onLogMessage('导出失败，请重试。',false)");
                }
            } else {
                notifyMyPage("window.onLogMessage && window.onLogMessage('已取消导出。',false)");
            }
        }
    }

    @Override
    protected void onPause() {
        try {
            saveSessionCookieSnapshot();
            CookieManager.getInstance().flush();
        } catch (Exception ignored) {
        }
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
        public void generateLog() {
            runOnUiThread(() -> {
                try {
                    final String info = generateLogFileJson();
                    notifyMyPage("window.onLogGenerated && window.onLogGenerated("
                            + JSONObject.quote(info) + ")");
                } catch (Exception error) {
                    appendLog("[log] generate failed: " + error.getMessage());
                    notifyMyPage("window.onLogError && window.onLogError('生成应用日志失败，请稍后重试。')");
                }
            });
        }

        @JavascriptInterface
        public void shareLogFile() {
            runOnUiThread(() -> shareLogInternal());
        }

        @JavascriptInterface
        public void exportLogFile() {
            runOnUiThread(() -> exportLogInternal());
        }

        @JavascriptInterface
        public void loadExams() {
            runOnUiThread(() -> startExamFetch(true));
        }

        @JavascriptInterface
        public void openPortal() {
            runOnUiThread(() -> onTabClicked(1));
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
        private final Set<String> scheduledOrderIds = new HashSet<>();

        void cancelAll() {
            try {
                AlarmManager alarmManager =
                        (AlarmManager) getSystemService(Context.ALARM_SERVICE);
                if (alarmManager == null) {
                    return;
                }
                for (String id : scheduledOrderIds) {
                    Intent intent = new Intent(MainActivity.this, LaundryAlarmReceiver.class);
                    PendingIntent pendingIntent = PendingIntent.getBroadcast(
                            MainActivity.this, id.hashCode(), intent,
                            PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
                    alarmManager.cancel(pendingIntent);
                }
                scheduledOrderIds.clear();
            } catch (Exception ignored) {
            }
        }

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
                scheduledOrderIds.add(id);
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

    private JSONArray fetchMachineTypes() throws Exception {
        String typeText = postForm("https://userapi.qiekj.com/machineModel/nearByList",
                "", "shopId=" + URLEncoder.encode(LAUNDRY_STORE_ID, "UTF-8"));
        JSONObject typeRoot = new JSONObject(typeText);
        if (typeRoot.optInt("code", -1) != 0) {
            throw new IOException("机器类型加载失败");
        }
        JSONObject typeData = typeRoot.optJSONObject("data");
        JSONArray items = typeData == null ? null : typeData.optJSONArray("items");
        JSONArray result = new JSONArray();
        if (items != null) {
            for (int i = 0; i < items.length(); i++) {
                JSONObject item = items.optJSONObject(i);
                if (item == null) {
                    continue;
                }
                JSONObject type = new JSONObject();
                type.put("id", item.optString("machineTypeId", ""));
                type.put("name", item.optString("machineTypeName", ""));
                type.put("idle", item.optInt("idleCount", 0));
                type.put("working", item.optInt("workingCount", 0));
                result.put(type);
            }
        }
        return result;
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
        // 先把上次成功读取的考试安排显示出来（与鸿蒙日历缓存一致），再走网络刷新。
        deliverCachedExams();
        String portalUrl;
        try {
            portalUrl = webViews[1].getUrl();
        } catch (Exception error) {
            portalUrl = "";
        }
        if (portalUrl == null || portalUrl.contains("authserver.njxzc.edu.cn")) {
            deliverExamError("no_session");
            return;
        }
        final String cookie = getEhallCookie();
        if (cookie.isEmpty()) {
            deliverExamError("no_session");
            return;
        }
        new Thread(() -> {
            try {
                String json = fetchExamJson(cookie);
                Log.i("NXXSJHB", "exam fetch ok");
                String label = examFetchedLabel();
                saveExamCache(json, label);
                deliverExams(json, json.equals("[]") ? "未找到考试安排" : "已读取考试安排", label);
            } catch (Exception error) {
                String message = error.getMessage() == null ? "" : error.getMessage();
                Log.i("NXXSJHB", "exam fetch failed: " + message);
                boolean needsWarmup = "LOGIN_REQUIRED".equals(message)
                        || message.startsWith("HTTP 403")
                        || message.startsWith("HTTP 302");
                if (allowWarmup && needsWarmup) {
                    // 门户登录态在，但 jwapp 子会话缺失（302/403）时：先走原生 HTTP 的
                    // serviceShow/gid；若 gid 入口仍被重定向到统一身份认证，说明是全新登录、
                    // 需要门户 WebView 做首次 CAS SSO，由 warmup 内部再走门户服务页补会话。
                    runOnUiThread(() -> warmupJwappNatively());
                } else {
                    deliverExamError("LOGIN_REQUIRED".equals(message) ? "login_required" : "generic");
                }
            }
        }).start();
    }

    private String mergeSetCookie(String cookieHeader, String setCookie) {
        if (setCookie == null) {
            return cookieHeader;
        }
        String pair = setCookie;
        int semi = pair.indexOf(';');
        if (semi >= 0) {
            pair = pair.substring(0, semi);
        }
        pair = pair.trim();
        int equal = pair.indexOf('=');
        if (equal <= 0) {
            return cookieHeader;
        }
        String name = pair.substring(0, equal).trim();
        StringBuilder kept = new StringBuilder();
        if (cookieHeader != null && !cookieHeader.isEmpty()) {
            for (String part : cookieHeader.split("; ")) {
                int e = part.indexOf('=');
                String partName = e >= 0 ? part.substring(0, e).trim() : part.trim();
                if (!part.isEmpty() && !partName.equals(name)) {
                    if (kept.length() > 0) {
                        kept.append("; ");
                    }
                    kept.append(part);
                }
            }
        }
        return kept.length() == 0 ? pair : kept + "; " + pair;
    }

    private static class HttpGetResult {
        int status;
        String cookie;
        String body;
        String location;
    }

    private HttpGetResult httpGetCollect(String url, String cookie, String accept,
                                         List<String> captured) throws Exception {
        HttpURLConnection connection = (HttpURLConnection) new URL(url).openConnection();
        connection.setInstanceFollowRedirects(false);
        connection.setConnectTimeout(10000);
        connection.setReadTimeout(12000);
        connection.setRequestMethod("GET");
        connection.setRequestProperty("User-Agent", PORTAL_DESKTOP_UA);
        connection.setRequestProperty("Accept", accept);
        connection.setRequestProperty("Referer", "https://ehall.njxzc.edu.cn/xsnew/index.html");
        if (cookie != null && !cookie.isEmpty()) {
            connection.setRequestProperty("Cookie", cookie);
        }
        int status = connection.getResponseCode();
        String merged = cookie == null ? "" : cookie;
        Map<String, List<String>> headers = connection.getHeaderFields();
        if (headers != null) {
            for (Map.Entry<String, List<String>> entry : headers.entrySet()) {
                if (entry.getKey() != null
                        && entry.getKey().equalsIgnoreCase("Set-Cookie")
                        && entry.getValue() != null) {
                    for (String value : entry.getValue()) {
                        captured.add(value);
                        merged = mergeSetCookie(merged, value);
                    }
                }
            }
        }
        String body = "";
        if (status >= 200 && status < 300) {
            body = readStream(connection.getInputStream());
        }
        HttpGetResult result = new HttpGetResult();
        result.status = status;
        result.cookie = merged;
        result.body = body;
        result.location = connection.getHeaderField("Location");
        connection.disconnect();
        return result;
    }

    /**
     * 门户登录态还在，但 jwapp 子会话缺失时，用《我的考试安排》服务的 gid 入口补会话：
     * serviceShow 拿 gid -> 打开带 gid 的 jwapp 入口 -> 服务端种下 _WEU@/jwapp/ 等 Cookie。
     * 先走原生 HTTP；如果 gid 入口仍被重定向到统一身份认证（全新登录尚无 _WEU），
     * 再让门户 WebView 走一次门户自己的服务页（ServiceShow + CAS SSO）补首次会话。
     */
    private void warmupJwappNatively() {
        if (jwappWarmupStarted) {
            return;
        }
        jwappWarmupStarted = true;
        final String baseUrl = "https://ehall.njxzc.edu.cn/jwapp/";
        final String initialCookie = getEhallCookie();
        new Thread(() -> {
            final List<String> captured = new ArrayList<>();
            final boolean[] needPortalBootstrap = {false};
            String currentCookie = initialCookie;
            StringBuilder log = new StringBuilder();
            try {
                String serviceShowUrl = "https://ehall.njxzc.edu.cn/serviceShow?serviceId="
                        + EXAM_SERVICE_ID + "&isMobile=0";
                HttpGetResult show = httpGetCollect(serviceShowUrl, currentCookie,
                        "application/json", captured);
                currentCookie = show.cookie;
                log.append("serviceShow=").append(show.status);
                if (show.status == 200 && show.body != null && !show.body.isEmpty()) {
                    JSONObject root = new JSONObject(show.body);
                    JSONObject data = root.optJSONObject("data");
                    JSONArray grants = data == null ? null : data.optJSONArray("grantData");
                    JSONObject grant = grants == null || grants.length() == 0
                            ? null : grants.optJSONObject(0);
                    String grantUrl = grant == null ? "" : grant.optString("serviceUrl", "");
                    if (!grantUrl.isEmpty()) {
                        String currentUrl = grantUrl;
                        for (int step = 0; step < 3; step++) {
                            HttpGetResult page = httpGetCollect(currentUrl, currentCookie,
                                    "text/html,application/xhtml+xml,*/*", captured);
                            currentCookie = page.cookie;
                            log.append(", grant=").append(page.status);
                            if (page.status >= 300 && page.status < 400 && page.location != null) {
                                String next = new URL(new URL(currentUrl), page.location).toString();
                                String host = Uri.parse(next).getHost();
                                if (host != null && host.contains("authserver")) {
                                    log.append(" -> authserver(portal bootstrap)");
                                    needPortalBootstrap[0] = true;
                                    break;
                                }
                                currentUrl = next;
                                continue;
                            }
                            break;
                        }
                    } else {
                        log.append(", grant url empty");
                    }
                }
            } catch (Exception error) {
                Log.i("NXXSJHB", "native jwapp warmup failed: " + error.getMessage());
            }
            final String logMessage = log.toString();
            runOnUiThread(() -> {
                try {
                    for (String value : captured) {
                        CookieManager.getInstance().setCookie(baseUrl, value);
                    }
                    CookieManager.getInstance().flush();
                } catch (Exception ignored) {
                }
                Log.i("NXXSJHB", "native jwapp warmup " + logMessage
                        + " setCookies=" + captured.size());
                jwappWarmupStarted = false;
                boolean portal = needPortalBootstrap[0];
                if (portal) {
                    bootstrapJwappViaPortal();
                }
                mainHandler.postDelayed(() -> startExamFetch(false), portal ? 11000 : 6000);
                mainHandler.postDelayed(() -> {
                    try {
                        saveSessionCookieSnapshot();
                    } catch (Exception ignored) {
                    }
                }, 800);
            });
        }).start();
    }

    private void bootstrapJwappViaPortal() {
        long now = System.currentTimeMillis();
        if (now < jwappBootstrapUntil) {
            return;
        }
        jwappBootstrapUntil = now + 12000;
        try {
            webViews[1].loadUrl("https://ehall.njxzc.edu.cn/xsnew/index.html#/ServiceShow?isMobile=0&wid="
                    + EXAM_SERVICE_ID);
        } catch (Exception ignored) {
            return;
        }
        Log.i("NXXSJHB", "jwapp bootstrap via portal: " + EXAM_SERVICE_ID);
        // 让门户自己的服务页完成首次 jwapp CAS SSO；成功后返回门户工作台。
        // 如果停在统一身份认证登录页，说明 CAS 会话已过期：保留登录页让用户登录，绝不自动跳走。
        mainHandler.postDelayed(() -> {
            try {
                String current = webViews[1].getUrl();
                if (current != null && current.contains("authserver.njxzc.edu.cn")) {
                    Log.i("NXXSJHB", "jwapp bootstrap: authserver login required, keeping login page");
                    return;
                }
                if (current == null
                        || !current.startsWith("https://ehall.njxzc.edu.cn/xsnew/index.html#/")
                        || current.contains("ServiceShow")) {
                    webViews[1].loadUrl("https://ehall.njxzc.edu.cn/xsnew/index.html#/");
                }
            } catch (Exception ignored) {
            }
        }, 15000);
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
        deliverExams(json, message, "");
    }

    private void deliverExams(String json, String message, String label) {
        String script = "window.onExams("
                + JSONObject.quote(json) + "," + JSONObject.quote(message) + ","
                + JSONObject.quote(label == null ? "" : label) + ")";
        mainHandler.post(() -> {
            try {
                webViews[0].evaluateJavascript(script, null);
            } catch (Exception ignored) {
            }
        });
    }

    private String[] loadExamCache() {
        SharedPreferences prefs = getSharedPreferences(EXAM_CACHE_PREFS, MODE_PRIVATE);
        String json = prefs.getString(EXAM_CACHE_JSON, null);
        if (json == null) {
            return null;
        }
        String label = prefs.getString(EXAM_CACHE_LABEL, "");
        return new String[]{json, label == null ? "" : label};
    }

    private void saveExamCache(String json, String label) {
        getSharedPreferences(EXAM_CACHE_PREFS, MODE_PRIVATE).edit()
                .putString(EXAM_CACHE_JSON, json)
                .putString(EXAM_CACHE_LABEL, label == null ? "" : label)
                .apply();
    }

    private String examFetchedLabel() {
        SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.CHINA);
        format.setTimeZone(TimeZone.getDefault());
        return format.format(new Date());
    }

    private void deliverCachedExams() {
        String[] cache = loadExamCache();
        if (cache != null) {
            deliverExams(cache[0], "已读取缓存的考试安排", cache[1]);
        }
    }

    private void deliverExamError(String kind) {
        String[] cache = loadExamCache();
        boolean hasCache = cache != null;
        String message;
        if ("no_session".equals(kind)) {
            message = hasCache
                    ? "门户登录状态已过期，当前显示的是上次保存的考试安排；请打开“门户”重新登录，再回到日历刷新。"
                    : "请先打开“门户”完成登录，再回到日历查看考试安排。";
        } else if ("login_required".equals(kind)) {
            message = hasCache
                    ? "门户登录状态已过期，当前显示的是上次保存的考试安排；请打开“门户”重新登录，再回到日历刷新。"
                    : "门户登录状态已过期，请打开“门户”重新登录，再回到日历刷新。";
        } else {
            message = hasCache
                    ? "读取考试安排失败，当前显示的是上次保存的考试安排，请检查网络后重试。"
                    : "读取考试安排失败，请检查网络后重试。";
        }
        if (hasCache) {
            deliverExams(cache[0], message, cache[1]);
        } else {
            deliverExams("[]", message, "");
        }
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
        connection.setRequestProperty("User-Agent", PORTAL_DESKTOP_UA);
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

    /**
     * 嵌在 ScrollView 里的 WebView：内层滚到顶/底后把手势交还给外层滚动，
     * 避免“正在进行”的订单 H5 占住纵向滑动。
     */
    private static class NestedScrollWebView extends WebView {
        private float lastY;

        NestedScrollWebView(Context context) {
            super(context);
        }

        @Override
        public boolean onTouchEvent(MotionEvent event) {
            switch (event.getActionMasked()) {
                case MotionEvent.ACTION_DOWN:
                    lastY = event.getY();
                    if (getParent() != null) {
                        getParent().requestDisallowInterceptTouchEvent(true);
                    }
                    break;
                case MotionEvent.ACTION_MOVE: {
                    float dy = event.getY() - lastY;
                    lastY = event.getY();
                    boolean atTop = !canScrollVertically(-1);
                    boolean atBottom = !canScrollVertically(1);
                    boolean pullingDown = dy > 0;
                    if (getParent() != null) {
                        getParent().requestDisallowInterceptTouchEvent(
                                !((pullingDown && atTop) || (!pullingDown && atBottom)));
                    }
                    break;
                }
                case MotionEvent.ACTION_UP:
                case MotionEvent.ACTION_CANCEL:
                    if (getParent() != null) {
                        getParent().requestDisallowInterceptTouchEvent(false);
                    }
                    break;
                default:
                    break;
            }
            return super.onTouchEvent(event);
        }
    }
}
