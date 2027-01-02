package com.example.nxxsjhcampushub;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.Build;

/**
 * 洗衣完成提醒：由订单页的过滤脚本根据剩余时间登记，本 Receiver 在预定时间弹出通知。
 */
public class LaundryAlarmReceiver extends BroadcastReceiver {
    static final String CHANNEL_ID = "laundry_reminders";

    @Override
    public void onReceive(Context context, Intent intent) {
        String id = intent.getStringExtra("id");
        String shop = intent.getStringExtra("shop");
        String machine = intent.getStringExtra("machine");
        String service = intent.getStringExtra("service");
        if (id == null || id.isEmpty()) {
            id = String.valueOf(System.currentTimeMillis());
        }

        NotificationManager manager = context.getSystemService(NotificationManager.class);
        if (manager == null) {
            return;
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationChannel channel = new NotificationChannel(
                    CHANNEL_ID, "洗衣完成提醒", NotificationManager.IMPORTANCE_HIGH);
            channel.setDescription("胖乖生活洗衣订单预计完成时提醒");
            manager.createNotificationChannel(channel);
        }

        Intent open = new Intent(context, MainActivity.class);
        open.setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        PendingIntent contentIntent = PendingIntent.getActivity(
                context, id.hashCode(), open,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

        String title = "洗衣完成提醒";
        StringBuilder text = new StringBuilder();
        if (machine != null && !machine.isEmpty()) {
            text.append(machine);
        } else if (service != null && !service.isEmpty()) {
            text.append(service);
        } else {
            text.append("洗衣订单");
        }
        text.append(" 可能已完成，请及时取衣。");
        if (shop != null && !shop.isEmpty()) {
            text.append("\n").append(shop);
        }

        Notification.Builder builder;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            builder = new Notification.Builder(context, CHANNEL_ID);
        } else {
            builder = new Notification.Builder(context);
        }
        builder.setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentTitle(title)
                .setContentText(text.toString())
                .setStyle(new Notification.BigTextStyle().bigText(text.toString()))
                .setContentIntent(contentIntent)
                .setAutoCancel(true);
        manager.notify(id.hashCode(), builder.build());
    }
}
