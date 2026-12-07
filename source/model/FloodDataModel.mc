import Toybox.Lang;
import Toybox.System;

(:background, :glance)
class FloodDataModel {

    // Storage Keys
    public static const KEY_FLOOD_DATA   = "flood_data";
    public static const KEY_LAST_UPDATED = "last_updated";
    public static const KEY_LATITUDE     = "cached_lat";
    public static const KEY_LONGITUDE    = "cached_lon";

    // Default Fallback Coordinates (Bangkok) if GPS has never locked yet
    public static const DEFAULT_LAT = 13.83;
    public static const DEFAULT_LON = 100.58;

    // Parsed State
    public var currentDischarge as Float = 0.0f;
    public var medianDischarge as Float  = 0.0f;
    public var maxDischarge as Float     = 0.0f;
    public var meanDischarge as Float    = 0.0f;
    public var surgeRatio as Float       = 0.0f;
    public var riskLabel as String       = "NO DATA";
    public var riskColor as Number       = Graphics.COLOR_LT_GRAY;
    public var hasData as Boolean        = false;
    public var lastUpdated as Number     = 0;

    var maxForecastDischarge as Float = 0.0f;
    var dischargeTrend as Array<Float> = [];
    var pastDaysCount as Number = 3;
    var isValid as Boolean = false;


    function initialize() {
        loadFromStorage();
    }

    // Save raw Open-Meteo dictionary and update state immediately
    public function saveAndParseData(data as Dictionary) as Void {
        Application.Storage.setValue(KEY_FLOOD_DATA, data);
        lastUpdated = Time.now().value();
        Application.Storage.setValue(KEY_LAST_UPDATED, lastUpdated);
        parseJson(data);
    }

    // Load cached payload from Application.Storage (zero network delay)
    public function loadFromStorage() as Boolean {
        var stored = Application.Storage.getValue(KEY_FLOOD_DATA);
        var ts = Application.Storage.getValue(KEY_LAST_UPDATED);
        if (ts instanceof Number) {
            lastUpdated = ts;
        }

        if (stored instanceof Dictionary) {
            parseJson(stored);
            return true;
        }
        return false;
    }

    // Persist GPS coordinates for both foreground and background requests
    public function saveCoordinates(lat as Double or Float, lon as Double or Float) as Void {
        Application.Storage.setValue(KEY_LATITUDE, lat.toFloat());
        Application.Storage.setValue(KEY_LONGITUDE, lon.toFloat());
    }

    public function getLatitude() as Float {
        var lat = Application.Storage.getValue(KEY_LATITUDE);
        return (lat instanceof Float || lat instanceof Double) ? lat.toFloat() : DEFAULT_LAT;
    }

    public function getLongitude() as Float {
        var lon = Application.Storage.getValue(KEY_LONGITUDE);
        return (lon instanceof Float || lon instanceof Double) ? lon.toFloat() : DEFAULT_LON;
    }

    public function hasCachedLocation() as Boolean {
        return Application.Storage.getValue(KEY_LATITUDE) != null;
    }

    // Check if cached data is older than maxAgeSeconds (e.g., 1800s = 30 mins)
    public function isDataStale(maxAgeSeconds as Number) as Boolean {
        if (!hasData || lastUpdated == 0) {
            return true;
        }
        return (Time.now().value() - lastUpdated) > maxAgeSeconds;
    }

    // Parses raw JSON payload returned by Open-Meteo
    // Parse Open-Meteo GloFAS JSON response
    public function parseJson(data as Dictionary) as Void {
        var daily = data["daily"];
        if (!(daily instanceof Dictionary)) {
            return;
        }

        var dischargeArr = daily["river_discharge"] as Array?;
        var medianArr    = daily["river_discharge_median"] as Array?;
        var maxArr       = daily["river_discharge_max"] as Array?;
        var meanArr      = daily["river_discharge_mean"] as Array?;

        // Index 3 corresponds to "today" when past_days = 3
        var todayIdx = 3;
        if (dischargeArr != null && dischargeArr.size() > todayIdx && dischargeArr[todayIdx] != null) {
            currentDischarge = (dischargeArr[todayIdx] as Number or Float).toFloat();
        } else if (dischargeArr != null && dischargeArr.size() > 0 && dischargeArr[0] != null) {
            currentDischarge = (dischargeArr[0] as Number or Float).toFloat();
        }

        if (medianArr != null && medianArr.size() > todayIdx && medianArr[todayIdx] != null) {
            medianDischarge = (medianArr[todayIdx] as Number or Float).toFloat();
        }

        if (maxArr != null && maxArr.size() > todayIdx && maxArr[todayIdx] != null) {
            maxDischarge = (maxArr[todayIdx] as Number or Float).toFloat();
        }

        if (meanArr != null && meanArr.size() > todayIdx && meanArr[todayIdx] != null) {
            meanDischarge = (meanArr[todayIdx] as Number or Float).toFloat();
        }

        // Build dischargeTrend array for the detail chart (all days)
        dischargeTrend = [];
        if (dischargeArr != null) {
            for (var i = 0; i < dischargeArr.size(); i++) {
                if (dischargeArr[i] != null) {
                    dischargeTrend.add((dischargeArr[i] as Number or Float).toFloat());
                }
            }
        }

        // Calculate max forecast discharge (from index pastDaysCount onwards)
        maxForecastDischarge = 0.0f;
        if (dischargeArr != null && dischargeArr.size() > pastDaysCount) {
            for (var i = pastDaysCount; i < dischargeArr.size(); i++) {
                if (dischargeArr[i] != null) {
                    var val = (dischargeArr[i] as Number or Float).toFloat();
                    if (val > maxForecastDischarge) {
                        maxForecastDischarge = val;
                    }
                }
            }
        }

        // Calculate Surge Ratio & Risk Classification
        if (medianDischarge > 0.0f) {
            surgeRatio = currentDischarge / medianDischarge;
        } else {
            surgeRatio = 1.0f;
        }

        if (surgeRatio >= 2.5f) {
            riskLabel = "SEVERE";
            riskColor = Graphics.COLOR_RED;
        } else if (surgeRatio >= 1.75f) {
            riskLabel = "HIGH";
            riskColor = Graphics.COLOR_ORANGE;
        } else if (surgeRatio >= 1.25f) {
            riskLabel = "WATCH";
            riskColor = Graphics.COLOR_YELLOW;
        } else {
            riskLabel = "NORMAL";
            riskColor = Graphics.COLOR_GREEN;
        }

        hasData = true;

        if (DEBUG) {
            System.println("FloodData: currentDischarge=" + currentDischarge.format("%.2f") + " medianDischarge=" + medianDischarge.format("%.2f") + " maxDischarge=" + maxDischarge.format("%.2f") + " meanDischarge=" + meanDischarge.format("%.2f") + " dischargeTrend.size=" + dischargeTrend.size());
        }
    }
 
}
