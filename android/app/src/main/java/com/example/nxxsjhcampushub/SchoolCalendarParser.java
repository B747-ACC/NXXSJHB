package com.example.nxxsjhcampushub;

import java.text.SimpleDateFormat;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 学校官网校历 PDF 的解析器，算法与鸿蒙版 SchoolCalendarStore 保持一致。
 * 不依赖 Android API，便于用 JVM 单元验证。
 */
public final class SchoolCalendarParser {
    private static final String[] WEEK_LABELS = {
            "十九", "十八", "十七", "十六", "十五", "十四", "十三", "十二", "十一",
            "十", "九", "八", "七", "六", "五", "四", "三", "二", "一"
    };
    private static final String[] TABLE_EVENT_LABELS = {
            "校运动会", "运动会", "校庆日", "中秋节", "国庆节", "元旦",
            "清明节", "劳动节", "端午节", "寒假", "暑假"
    };
    private static final String[] HOLIDAY_EVENT_LABELS = {
            "中秋节", "国庆节", "元旦", "清明节", "劳动节", "端午节"
    };

    public static class Event {
        public String id;
        public String date;
        public String endDate;
        public String title;
        public String kind;
        public String note;
    }

    public static class Term {
        public String id;
        public String name;
        public String start;
        public String end;
        public int weekCount;
    }

    public static class Vacation {
        public String label;
        public String start;
        public String end;
    }

    public static class Data {
        public String title;
        public List<Term> terms = new ArrayList<>();
        public List<Vacation> openings = new ArrayList<>();
        public List<Vacation> vacations = new ArrayList<>();
        public List<Event> events = new ArrayList<>();
        public String sourcePdfUrl;
        public long fetchedAt;
        public String fetchedLabel;
    }

    private static final class DateRef {
        int month;
        int day;
    }

    private static final class Page {
        int semester;
        int firstYear;
        int secondYear;
        String calendarTitle;
        String termName;
        String classStart;
        String registrationStart;
        String registrationEnd;
        String vacationStart;
        String vacationLabel;
        String vacationNote;
        int weekCount;
        List<Vacation> openings = new ArrayList<>();
        List<Event> events = new ArrayList<>();
    }

    private SchoolCalendarParser() {
    }

    public static Data parse(List<String> rawPages, String pdfUrl, long now) {
        if (rawPages == null || rawPages.isEmpty()) {
            return null;
        }
        List<Page> pages = new ArrayList<>();
        for (String raw : rawPages) {
            if (raw == null || raw.trim().isEmpty()) {
                continue;
            }
            Page page = parsePage(raw);
            if (page != null) {
                pages.add(page);
            }
        }
        if (pages.isEmpty()) {
            return null;
        }
        Collections.sort(pages, new Comparator<Page>() {
            @Override
            public int compare(Page left, Page right) {
                return Integer.compare(left.semester, right.semester);
            }
        });
        return build(pages, pdfUrl, now);
    }

    private static Data build(List<Page> pages, String pdfUrl, long now) {
        Page primary = pages.get(0);
        Data data = new Data();
        data.title = primary.calendarTitle;
        data.sourcePdfUrl = pdfUrl;
        data.fetchedAt = now;
        data.fetchedLabel = new SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.CHINA)
                .format(new Date(now));

        List<Event> events = new ArrayList<>();
        for (Page page : pages) {
            String fallbackEnd = addDays(page.classStart, page.weekCount * 7 - 3);
            String termEnd = page.vacationStart.isEmpty()
                    ? fallbackEnd : addDays(page.vacationStart, -1);
            Term term = new Term();
            term.id = page.firstYear + "-" + page.secondYear + "-" + page.semester;
            term.name = page.termName;
            term.start = page.classStart;
            term.end = termEnd;
            term.weekCount = page.weekCount;
            data.terms.add(term);
            data.openings.addAll(page.openings);
            events.addAll(page.events);

            if (!page.vacationStart.isEmpty()) {
                String vacationEnd = page.vacationStart;
                if ("寒假".equals(page.vacationLabel)) {
                    for (Page other : pages) {
                        if (other.semester == 2 && !other.registrationStart.isEmpty()) {
                            vacationEnd = addDays(other.registrationStart, -1);
                            break;
                        }
                    }
                } else if ("暑假".equals(page.vacationLabel)) {
                    int year = Integer.parseInt(page.vacationStart.substring(0, 4));
                    vacationEnd = addDays(firstMondayOfSeptember(year), -1);
                }
                Vacation vacation = new Vacation();
                vacation.label = page.vacationLabel;
                vacation.start = page.vacationStart;
                vacation.end = vacationEnd;
                data.vacations.add(vacation);

                Event event = new Event();
                event.id = "auto-" + page.firstYear + "-" + page.semester + "-vacation";
                event.date = page.vacationStart;
                event.endDate = vacationEnd;
                event.title = page.vacationLabel;
                event.kind = "假期";
                event.note = page.vacationNote;
                events.add(event);
            }
        }

        List<Event> unique = new ArrayList<>();
        List<String> seen = new ArrayList<>();
        for (Event event : events) {
            String key = event.title + "|" + event.date + "|" + event.endDate;
            if (seen.contains(key)) {
                continue;
            }
            seen.add(key);
            unique.add(event);
        }
        Collections.sort(unique, new Comparator<Event>() {
            @Override
            public int compare(Event left, Event right) {
                int byDate = left.date.compareTo(right.date);
                if (byDate != 0) {
                    return byDate;
                }
                int byEnd = left.endDate.compareTo(right.endDate);
                if (byEnd != 0) {
                    return byEnd;
                }
                return left.title.compareTo(right.title);
            }
        });
        data.events = unique;
        return data;
    }

    private static Page parsePage(String raw) {
        String flat = raw.replaceAll("\\s+", "");
        Matcher titleMatcher = Pattern.compile(
                "(\\d{4})[-—–](\\d{4})学年第([一二])学期校历").matcher(flat);
        if (!titleMatcher.find()) {
            return null;
        }
        int firstYear = Integer.parseInt(titleMatcher.group(1));
        int secondYear = Integer.parseInt(titleMatcher.group(2));
        int semester = "一".equals(titleMatcher.group(3)) ? 1 : 2;
        List<String> notes = extractNotes(raw);

        String mainNote = "";
        List<DateRef> mainDates = new ArrayList<>();
        for (String note : notes) {
            if (note.contains("正式上课") && note.contains("报到")) {
                List<DateRef> dates = extractDateRefs(note);
                if (dates.size() >= 2 && dates.size() <= 4
                        && dates.size() > mainDates.size()) {
                    mainNote = note;
                    mainDates = dates;
                }
            }
        }
        if (mainDates.size() < 2) {
            return null;
        }
        String classStart = dateKeyFromRef(mainDates.get(mainDates.size() - 1), firstYear);
        String registrationStart = dateKeyFromRef(mainDates.get(0), firstYear);
        String registrationEnd = dateKeyFromRef(
                mainDates.get(mainDates.size() - 2), firstYear);

        String vacationStart = "";
        String vacationLabel = "";
        String vacationNote = "";
        for (String note : notes) {
            if (note.contains("开始放") && (note.contains("寒假") || note.contains("暑假"))) {
                List<DateRef> dates = extractDateRefs(note);
                if (!dates.isEmpty()) {
                    vacationStart = dateKeyFromRef(dates.get(0), firstYear);
                    vacationLabel = note.contains("寒假") ? "寒假" : "暑假";
                    vacationNote = note;
                    break;
                }
            }
        }

        String[] lines = raw.split("\\r?\\n");
        List<String> weekRows = new ArrayList<>();
        boolean started = false;
        boolean haveCurrent = false;
        String currentContent = "";
        for (String rawLine : lines) {
            String line = rawLine.trim();
            if (line.isEmpty()) {
                continue;
            }
            if (line.startsWith("说明")) {
                break;
            }
            String withoutMonthPrefix = line.replaceFirst("^\\d{1,2}\\s*月\\s*", "");
            String weekLabel = "";
            String remainder = "";
            for (String label : WEEK_LABELS) {
                if (withoutMonthPrefix.startsWith(label + " ")) {
                    weekLabel = label;
                    remainder = withoutMonthPrefix.substring(label.length()).trim();
                    break;
                }
            }
            if (!weekLabel.isEmpty()) {
                // PDF text includes the weekday header "一 二 三 四 五 六 日" before
                // the first real week row; it has no day number and must be skipped.
                if ("一".equals(weekLabel) && remainder.contains("二")
                        && !Pattern.compile("\\d").matcher(remainder).find()) {
                    continue;
                }
                if (haveCurrent) {
                    weekRows.add(currentContent);
                }
                currentContent = remainder;
                haveCurrent = true;
                started = true;
                continue;
            }
            if (!started) {
                continue;
            }
            if (line.matches("^\\d{1,2}\\s*月$")) {
                continue;
            }
            if (line.startsWith("周次") || line.startsWith("月份")
                    || line.startsWith("南京") || line.contains("学年")) {
                continue;
            }
            if (haveCurrent) {
                currentContent = currentContent + " " + line;
            }
        }
        if (haveCurrent) {
            weekRows.add(currentContent);
        }
        if (weekRows.isEmpty()) {
            return null;
        }

        Page page = new Page();
        page.semester = semester;
        page.firstYear = firstYear;
        page.secondYear = secondYear;
        page.calendarTitle = firstYear + "-" + secondYear + "学年校历";
        page.termName = firstYear + "-" + secondYear + "学年"
                + (semester == 1 ? "第一学期" : "第二学期");
        page.classStart = classStart;
        page.registrationStart = registrationStart;
        page.registrationEnd = registrationEnd;
        page.vacationStart = vacationStart;
        page.vacationLabel = vacationLabel;
        page.vacationNote = vacationNote;
        page.weekCount = weekRows.size();

        String idBase = "auto-" + firstYear + "-" + semester + "-";
        for (int weekIndex = 0; weekIndex < weekRows.size(); weekIndex++) {
            String content = weekRows.get(weekIndex);
            List<String> missingDates = new ArrayList<>();
            for (int dayIndex = 0; dayIndex < 7; dayIndex++) {
                String dateKey = addDays(classStart, weekIndex * 7 + dayIndex);
                int dayNumber = LocalDate.parse(dateKey).getDayOfMonth();
                if (!containsDayNumber(content, dayNumber)) {
                    missingDates.add(dateKey);
                }
            }
            if (missingDates.isEmpty()) {
                continue;
            }
            String tableLabel = findTableEventLabel(content);
            if (tableLabel.isEmpty() || "寒假".equals(tableLabel) || "暑假".equals(tableLabel)) {
                continue;
            }
            String title = "运动会".equals(tableLabel) ? "校运动会" : tableLabel;
            boolean holiday = isHolidayLabel(tableLabel);
            Event event = new Event();
            event.id = idBase + "table-" + weekIndex + "-" + tableLabel;
            event.date = missingDates.get(0);
            event.endDate = missingDates.get(missingDates.size() - 1);
            event.title = title;
            event.kind = holiday ? "假期" : "活动";
            event.note = holiday ? "具体假期安排以学校通知为准。" : "校历标注。";
            page.events.add(event);
        }

        for (int i = 0; i < notes.size(); i++) {
            String note = notes.get(i);
            if (note.contains("新生") && note.contains("报到")
                    && !note.contains("除新生外")) {
                Matcher grade = Pattern.compile("(\\d{4})级").matcher(note);
                List<DateRef> dates = extractDateRefs(note);
                if (grade.find() && !dates.isEmpty()) {
                    String title = grade.group(1) + "级";
                    if (note.contains("专转本")) {
                        title += "“专转本”";
                    }
                    title += "新生报到";
                    String date = dateKeyFromRef(dates.get(0), firstYear);
                    Event event = new Event();
                    event.id = idBase + "note-newstudent-" + i;
                    event.date = date;
                    event.endDate = date;
                    event.title = title;
                    event.kind = "新生";
                    event.note = note;
                    page.events.add(event);
                }
            }
            if (note.contains("为") && note.contains("日")
                    && !note.contains("报到") && !note.contains("开始放")) {
                Matcher eventMatcher = Pattern.compile("(\\d{1,2})月(\\d{1,2})日为([^。]+)")
                        .matcher(note);
                if (eventMatcher.find()) {
                    int month = Integer.parseInt(eventMatcher.group(1));
                    int day = Integer.parseInt(eventMatcher.group(2));
                    Event event = new Event();
                    event.id = idBase + "note-event-" + i;
                    event.date = dateKeyOfParts(inferYearForMonth(month, firstYear),
                            month, day);
                    event.endDate = event.date;
                    event.title = eventMatcher.group(3);
                    event.kind = "活动";
                    event.note = note;
                    page.events.add(event);
                }
            }
        }

        Event registration = new Event();
        registration.id = idBase + "registration";
        registration.date = registrationStart;
        registration.endDate = registrationEnd;
        registration.title = semester == 1 ? "在校生报到" : "第二学期学生报到";
        registration.kind = "开学";
        registration.note = mainNote;
        page.events.add(registration);

        Event firstClass = new Event();
        firstClass.id = idBase + "first-class";
        firstClass.date = classStart;
        firstClass.endDate = classStart;
        firstClass.title = page.termName.substring(page.termName.indexOf("学年") + 2)
                + "正式上课";
        firstClass.kind = "开学";
        firstClass.note = mainNote;
        page.events.add(firstClass);

        Vacation opening = new Vacation();
        opening.label = semester == 1 ? "第一学期报到" : "第二学期报到";
        opening.start = registrationStart;
        opening.end = registrationEnd;
        page.openings.add(opening);
        return page;
    }

    private static List<DateRef> extractDateRefs(String text) {
        String flat = text.replaceAll("\\s+", "");
        List<DateRef> refs = new ArrayList<>();
        Matcher matcher = Pattern.compile("(?:(\\d{1,2})月)?(\\d{1,2})日").matcher(flat);
        int lastMonth = 0;
        while (matcher.find()) {
            if (matcher.group(1) != null) {
                lastMonth = Integer.parseInt(matcher.group(1));
            }
            if (lastMonth > 0) {
                DateRef ref = new DateRef();
                ref.month = lastMonth;
                ref.day = Integer.parseInt(matcher.group(2));
                refs.add(ref);
            }
        }
        return refs;
    }

    private static List<String> extractNotes(String raw) {
        String flat = raw.replaceAll("\\s+", "");
        int index = flat.indexOf("说明");
        if (index < 0) {
            return new ArrayList<>();
        }
        String tail = flat.substring(index).replaceFirst("^说明[:：]?", "");
        String[] parts = tail.split("\\d+\\.");
        List<String> notes = new ArrayList<>();
        for (int i = 1; i < parts.length; i++) {
            String note = parts[i].trim();
            if (!note.isEmpty()) {
                notes.add(note);
            }
        }
        return notes;
    }

    private static boolean containsDayNumber(String content, int day) {
        Matcher matcher = Pattern.compile("\\d+").matcher(content);
        while (matcher.find()) {
            try {
                if (Integer.parseInt(matcher.group()) == day) {
                    return true;
                }
            } catch (NumberFormatException ignored) {
            }
        }
        return false;
    }

    private static String findTableEventLabel(String content) {
        for (String label : TABLE_EVENT_LABELS) {
            if (content.contains(label)) {
                return label;
            }
        }
        return "";
    }

    private static boolean isHolidayLabel(String label) {
        for (String holiday : HOLIDAY_EVENT_LABELS) {
            if (holiday.equals(label)) {
                return true;
            }
        }
        return false;
    }

    private static int inferYearForMonth(int month, int firstYear) {
        return month >= 8 ? firstYear : firstYear + 1;
    }

    private static String dateKeyFromRef(DateRef ref, int firstYear) {
        return dateKeyOfParts(inferYearForMonth(ref.month, firstYear), ref.month, ref.day);
    }

    private static String pad2(int value) {
        return value < 10 ? "0" + value : String.valueOf(value);
    }

    private static String dateKeyOfParts(int year, int month, int day) {
        return year + "-" + pad2(month) + "-" + pad2(day);
    }

    private static String addDays(String key, int days) {
        LocalDate date = LocalDate.parse(key).plusDays(days);
        return dateKeyOfParts(date.getYear(), date.getMonthValue(), date.getDayOfMonth());
    }

    private static String firstMondayOfSeptember(int year) {
        LocalDate date = LocalDate.of(year, 9, 1)
                .with(TemporalAdjusters.firstInMonth(DayOfWeek.MONDAY));
        return dateKeyOfParts(date.getYear(), date.getMonthValue(), date.getDayOfMonth());
    }
}
