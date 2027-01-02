package com.example.nxxsjhcampushub;

import com.tom_roush.pdfbox.pdmodel.PDDocument;
import com.tom_roush.pdfbox.text.PDFTextStripper;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 从学校官网校历页面取最新 PDF，提取文本，解析成 Android 日历使用的 JSON。
 */
public final class SchoolCalendarService {
    private static final String CALENDAR_PAGE =
            "https://www.njxzc.edu.cn/7238/list.psp";
    private static final String USER_AGENT =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
                    + "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36";

    private SchoolCalendarService() {
    }

    public static String load() throws Exception {
        String html = getText(CALENDAR_PAGE);
        Matcher match = Pattern.compile("pdfsrc=\"([^\"]+\\.pdf)\"").matcher(html);
        if (!match.find()) {
            throw new IOException("pdf link not found");
        }
        String pdfUrl = resolveUrl(match.group(1));
        byte[] bytes = getBytes(pdfUrl);
        if (bytes.length == 0) {
            throw new IOException("empty PDF");
        }
        List<String> pages = new ArrayList<>();
        try (PDDocument document = PDDocument.load(new ByteArrayInputStream(bytes))) {
            int pageCount = document.getNumberOfPages();
            for (int i = 0; i < pageCount; i++) {
                PDFTextStripper stripper = new PDFTextStripper();
                stripper.setStartPage(i + 1);
                stripper.setEndPage(i + 1);
                String text = stripper.getText(document);
                if (text != null && !text.trim().isEmpty()) {
                    pages.add(text);
                }
            }
        }
        SchoolCalendarParser.Data data = SchoolCalendarParser.parse(
                pages, pdfUrl, System.currentTimeMillis());
        if (data == null) {
            throw new IOException("no calendar pages parsed");
        }
        return toJson(data);
    }

    private static String toJson(SchoolCalendarParser.Data data) throws Exception {
        JSONObject root = new JSONObject();
        root.put("title", data.title);
        root.put("sourcePdfUrl", data.sourcePdfUrl);
        root.put("fetchedAt", data.fetchedAt);
        root.put("fetchedLabel", data.fetchedLabel);

        JSONArray terms = new JSONArray();
        for (SchoolCalendarParser.Term term : data.terms) {
            JSONObject item = new JSONObject();
            item.put("id", term.id);
            item.put("name", term.name);
            item.put("start", term.start);
            item.put("end", term.end);
            item.put("weekCount", term.weekCount);
            terms.put(item);
        }
        root.put("terms", terms);

        JSONArray events = new JSONArray();
        for (SchoolCalendarParser.Event event : data.events) {
            JSONObject item = new JSONObject();
            item.put("id", event.id);
            item.put("date", event.date);
            item.put("endDate", event.endDate);
            item.put("title", event.title);
            item.put("kind", event.kind);
            item.put("note", event.note);
            events.put(item);
        }
        root.put("events", events);

        JSONArray vacations = new JSONArray();
        for (SchoolCalendarParser.Vacation vacation : data.vacations) {
            JSONObject item = new JSONObject();
            item.put("label", vacation.label);
            item.put("start", vacation.start);
            item.put("end", vacation.end);
            vacations.put(item);
        }
        root.put("vacations", vacations);
        return root.toString();
    }

    private static String resolveUrl(String value) {
        if (value.startsWith("//")) {
            return "https:" + value;
        }
        if (value.startsWith("/")) {
            return "https://www.njxzc.edu.cn" + value;
        }
        if (!value.startsWith("http")) {
            return "https://www.njxzc.edu.cn/" + value;
        }
        return value;
    }

    private static String getText(String url) throws IOException {
        return new String(getBytes(url), StandardCharsets.UTF_8);
    }

    private static byte[] getBytes(String url) throws IOException {
        HttpURLConnection connection = (HttpURLConnection) new URL(url).openConnection();
        connection.setConnectTimeout(10000);
        connection.setReadTimeout(20000);
        connection.setRequestProperty("User-Agent", USER_AGENT);
        try {
            int status = connection.getResponseCode();
            if (status != 200) {
                throw new IOException("HTTP " + status + " " + url);
            }
            try (InputStream input = connection.getInputStream();
                 ByteArrayOutputStream output = new ByteArrayOutputStream()) {
                byte[] buffer = new byte[8192];
                int count;
                while ((count = input.read(buffer)) != -1) {
                    output.write(buffer, 0, count);
                }
                return output.toByteArray();
            }
        } finally {
            connection.disconnect();
        }
    }
}
