/*
 * Copyright (C) 2020 The LineageOS Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

package com.xiaomi.spes.parts.refreshrate;

import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.UserHandle;
import android.provider.Settings;
import androidx.preference.PreferenceManager;

public final class RefreshUtils {

    private static final String REFRESH_CONTROL = "refresh_control";
    private static final String REFRESH_SERVICE = "refresh_service";

    static final String KEY_PEAK_REFRESH_RATE = "peak_refresh_rate";
    static final String KEY_MIN_REFRESH_RATE = "min_refresh_rate";
    private static final String KEY_PREFERRED_REFRESH_RATE = "preferred_refresh_rate";
    private final Context mContext;

    protected static final int STATE_DEFAULT = 0;
    protected static final int STATE_STANDARD = 1;
    protected static final int STATE_HIGH = 2;

    private static final float REFRESH_STATE_DEFAULT = 90f;
    private static final float REFRESH_STATE_STANDARD = 60f;
    private static final float REFRESH_STATE_HIGH = 90f;

    private static final String REFRESH_STANDARD = "refresh.standard=";
    private static final String REFRESH_HIGH = "refresh.high=";

    private static boolean isAppInList = false;
    private static float defaultMaxRate;
    private static float defaultMinRate;

    private SharedPreferences mSharedPrefs;

    protected RefreshUtils(Context context) {
        mSharedPrefs = PreferenceManager.getDefaultSharedPreferences(context);
        mContext = context;
    }

    public static void initialize(Context context) {
        // Arrow Settings otherwise displays 0 Hz when no preference has been saved.
        if (Settings.System.getString(context.getContentResolver(), KEY_PREFERRED_REFRESH_RATE) == null) {
            float peak = Settings.System.getFloat(context.getContentResolver(),
                    KEY_PEAK_REFRESH_RATE, REFRESH_STATE_DEFAULT);
            Settings.System.putFloat(context.getContentResolver(), KEY_PREFERRED_REFRESH_RATE,
                    peak > 0 ? peak : REFRESH_STATE_DEFAULT);
        }
        if (isServiceEnabled(context)) startService(context);
    }

    public static void startService(Context context) {
        context.startServiceAsUser(new Intent(context, RefreshService.class),
                UserHandle.CURRENT);
        PreferenceManager.getDefaultSharedPreferences(context).edit().putString(REFRESH_SERVICE, "true").apply();
    }

    protected static void stopService(Context context) {
        context.stopService(new Intent(context, RefreshService.class));
        PreferenceManager.getDefaultSharedPreferences(context).edit().putString(REFRESH_SERVICE, "false").apply();
    }

    protected static boolean isServiceEnabled(Context context) {
        return true;
    }

    private void writeValue(String profiles) {
        mSharedPrefs.edit().putString(REFRESH_CONTROL, profiles).apply();
    }


    private String getValue() {
        String value = mSharedPrefs.getString(REFRESH_CONTROL, null);

        if (value == null || value.isEmpty()) {
            value = REFRESH_STANDARD + ":" + REFRESH_HIGH;
            writeValue(value);
        }
        return value;
    }

    protected void writePackage(String packageName, int mode) {
        String value = getValue();
        value = value.replace(packageName + ",", "");
        String[] modes = value.split(":");
        String finalString;

        switch (mode) {
            case STATE_STANDARD:
                modes[0] = modes[0] + packageName + ",";
                break;
            case STATE_HIGH:
                modes[1] = modes[1] + packageName + ",";
                break;
        }

        finalString = modes[0] + ":" + modes[1];

        writeValue(finalString);
    }

    protected int getStateForPackage(String packageName) {
        String value = getValue();
        String[] modes = value.split(":");
        int state = STATE_DEFAULT;
        if (modes[0].contains(packageName + ",")) {
            state = STATE_STANDARD;
        } else if (modes[1].contains(packageName + ",")) {
            state = STATE_HIGH;
        }
        return state;
    }

    static synchronized void setDefaultRefreshRate(Context context) {
        if (!isAppInList) return;
        isAppInList = false;
        writeRates(context, defaultMinRate, defaultMaxRate);
    }

    static synchronized void selectGlobalRates(Context context, float min, float max) {
        // A manual choice supersedes the current temporary per-app override.
        isAppInList = false;
        writeRates(context, min, max);
        Settings.System.putFloat(context.getContentResolver(), KEY_PREFERRED_REFRESH_RATE, max);
    }

    private static void writeRates(Context context, float min, float max) {
        // Raise the ceiling first when moving to 90 Hz, lower the floor first for 60 Hz.
        if (max >= REFRESH_STATE_HIGH) {
            Settings.System.putFloat(context.getContentResolver(), KEY_PEAK_REFRESH_RATE, max);
            Settings.System.putFloat(context.getContentResolver(), KEY_MIN_REFRESH_RATE, min);
        } else {
            Settings.System.putFloat(context.getContentResolver(), KEY_MIN_REFRESH_RATE, min);
            Settings.System.putFloat(context.getContentResolver(), KEY_PEAK_REFRESH_RATE, max);
        }
    }

    protected void setRefreshRate(String packageName) {
        int state = getStateForPackage(packageName);
        synchronized (RefreshUtils.class) {
            if (state == STATE_DEFAULT) {
                setDefaultRefreshRate(mContext);
                return;
            }
            if (!isAppInList) {
                defaultMaxRate = Settings.System.getFloat(mContext.getContentResolver(),
                        KEY_PEAK_REFRESH_RATE, REFRESH_STATE_DEFAULT);
                defaultMinRate = Settings.System.getFloat(mContext.getContentResolver(),
                        KEY_MIN_REFRESH_RATE, REFRESH_STATE_STANDARD);
            }
            float max = state == STATE_STANDARD ? REFRESH_STATE_STANDARD : REFRESH_STATE_HIGH;
            isAppInList = true;
            writeRates(mContext, Math.min(defaultMinRate, max), max);
        }
    }
}
