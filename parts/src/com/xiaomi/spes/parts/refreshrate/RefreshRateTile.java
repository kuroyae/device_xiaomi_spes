package com.xiaomi.spes.parts.refreshrate;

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
        String label = getString(R.string.refresh_rate_tile);
        String value = mode == Mode.AUTO ? getString(R.string.refresh_rate_auto)
                : mode == Mode.HIGH ? "90 Hz" : "60 Hz";
        tile.setLabel(label);
        tile.setSubtitle(value);
        tile.setContentDescription(label + ", " + value);
        tile.setState(mode == Mode.STANDARD ? Tile.STATE_INACTIVE : Tile.STATE_ACTIVE);
        tile.updateTile();
    }
}
