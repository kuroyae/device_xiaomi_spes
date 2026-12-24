/*
 * SPDX-License-Identifier: GPL-2.0-or-later
 */
package com.xiaomi.spes.parts.hbm;

import android.content.Context;
import android.content.SharedPreferences;
import android.os.PowerManager;
import android.provider.Settings;

import androidx.preference.PreferenceManager;

import com.xiaomi.spes.parts.utils.FileUtils;

/** Switches HBM and puts the previous brightness back when it goes off. */
final class HBMUtils {
    private static final String HBM = "/sys/devices/platform/soc/soc:qcom,dsi-display-primary/hbm";
    private static final String BACKLIGHT = "/sys/class/backlight/panel0-backlight/brightness";
    private static final String KEY_SAVED_BACKLIGHT = "hbm_saved_backlight";
    private static final String KEY_SAVED_BRIGHTNESS = "hbm_saved_brightness";

    private HBMUtils() {}

    static synchronized void setEnabled(Context context, boolean enabled) {
        SharedPreferences prefs = PreferenceManager.getDefaultSharedPreferences(context);
        if (enabled) {
            if (!prefs.contains(KEY_SAVED_BRIGHTNESS)) {
                prefs.edit()
                        .putString(KEY_SAVED_BACKLIGHT, FileUtils.readOneLine(BACKLIGHT))
                        .putInt(KEY_SAVED_BRIGHTNESS, Settings.System.getInt(
                                context.getContentResolver(),
                                Settings.System.SCREEN_BRIGHTNESS, 128))
                        .commit();
            }
            FileUtils.writeLine(HBM, "1");
            FileUtils.writeLine(BACKLIGHT, "2047");
            Settings.System.putInt(context.getContentResolver(),
                    Settings.System.SCREEN_BRIGHTNESS, 255);
            return;
        }

        FileUtils.writeLine(HBM, "0");
        if (!prefs.contains(KEY_SAVED_BRIGHTNESS)) {
            return;
        }
        Settings.System.putInt(context.getContentResolver(),
                Settings.System.SCREEN_BRIGHTNESS, prefs.getInt(KEY_SAVED_BRIGHTNESS, 128));
        String backlight = prefs.getString(KEY_SAVED_BACKLIGHT, null);
        // Writing the node while the screen is off would light the panel.
        if (backlight != null && context.getSystemService(PowerManager.class).isInteractive()) {
            FileUtils.writeLine(BACKLIGHT, backlight);
        }
        prefs.edit().remove(KEY_SAVED_BACKLIGHT).remove(KEY_SAVED_BRIGHTNESS).commit();
    }
}
