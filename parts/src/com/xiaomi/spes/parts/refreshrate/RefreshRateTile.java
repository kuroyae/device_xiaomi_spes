package com.xiaomi.spes.parts.refreshrate;

import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.Typeface;
import android.graphics.drawable.Icon;
import android.provider.Settings;
import android.service.quicksettings.Tile;
import android.service.quicksettings.TileService;

import com.xiaomi.spes.parts.R;

public final class RefreshRateTile extends TileService {
    private enum Mode {
        AUTO, HIGH, STANDARD
    }

    private Mode currentMode() {
        float peak = Settings.System.getFloat(getContentResolver(),
                RefreshUtils.KEY_PEAK_REFRESH_RATE, 90f);
        float min = Settings.System.getFloat(getContentResolver(),
                RefreshUtils.KEY_MIN_REFRESH_RATE, 60f);
        if (Math.round(min) >= 90) return Mode.HIGH;
        return Math.round(peak) == 60 ? Mode.STANDARD : Mode.AUTO;
    }

    @Override
    public void onStartListening() {
        super.onStartListening();
        updateTile();
    }

    @Override
    public void onClick() {
        super.onClick();
        switch (currentMode()) {
            case AUTO:
                RefreshUtils.selectGlobalRates(this, 90f, 90f);
                break;
            case HIGH:
                RefreshUtils.selectGlobalRates(this, 60f, 60f);
                break;
            case STANDARD:
                RefreshUtils.selectGlobalRates(this, 60f, 90f);
                break;
        }
        updateTile();
    }

    private void updateTile() {
        Tile tile = getQsTile();
        if (tile == null) return;
        Mode mode = currentMode();
        String name = getString(R.string.refresh_rate_tile);
        String value = mode == Mode.AUTO ? getString(R.string.refresh_rate_auto)
                : mode == Mode.HIGH ? "90 Hz" : "60 Hz";
        // Small tiles have no subtitle and only redraw when the label or state changes.
        tile.setLabel(value);
        tile.setSubtitle(name);
        tile.setContentDescription(name + ", " + value);
        tile.setIcon(createIcon(mode == Mode.AUTO ? "Auto" : mode == Mode.HIGH ? "90" : "60"));
        tile.setState(mode == Mode.STANDARD ? Tile.STATE_INACTIVE : Tile.STATE_ACTIVE);
        tile.updateTile();
    }

    /** Draws the rate above "Hz". Quick Settings applies the tint. */
    private Icon createIcon(String rate) {
        float dp = getResources().getDisplayMetrics().density;
        int size = Math.round(24 * dp);
        Bitmap bitmap = Bitmap.createBitmap(getResources().getDisplayMetrics(), size, size,
                Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(bitmap);
        Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
        paint.setColor(Color.WHITE);
        paint.setTextAlign(Paint.Align.CENTER);
        paint.setTypeface(Typeface.DEFAULT_BOLD);
        paint.setTextSize(17 * dp);
        float width = paint.measureText(rate);
        if (width > size) paint.setTextSize(paint.getTextSize() * size / width);
        canvas.drawText(rate, size / 2f, 14 * dp, paint);
        paint.setTextSize(9 * dp);
        canvas.drawText("Hz", size / 2f, 23 * dp, paint);
        return Icon.createWithBitmap(bitmap);
    }
}
