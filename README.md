# 🌊 FloodAware for Garmin Connect IQ

**FloodAware** is an open-source Garmin wearable widget that tracks real-time river discharge levels and flood risk forecasts using the **Open-Meteo Flood API** (GloFAS model). 

Part of the `*Aware` widget suite by **Australis_IQ**.

---

### ✨ Features
* **Foreground Data Fetch:** Retrieves flood data on widget launch via the Open-Meteo Flood API.
* **Background Sync:** Periodic background worker (`Toybox.Background`) to fetch fresh data automatically every 30 minutes.
* **Flood Risk Classification:** Dynamic status badge (`NORMAL`, `WATCH`, `HIGH`, `SEVERE`) with color-coded risk level based on surge ratio.
* **Current Discharge Display:** Shows live river discharge level ($m^3/s$) on the main view.
* **10-Day Trend Chart:** Detail view with past/forecast discharge graph and peak forecast indicator.
* **Offline Caching:** Persists the latest payload using `Application.Storage` for instant loading without network delays.
* **Companion Web Link:** Seamless transition to view expanded historical trends and details online.

### 🛠️ Tech Stack
* **Language:** Monkey C
* **API:** Open-Meteo Global Flood API (`GloFAS`)
* **Target Devices:** vivoactive4, fenix6xpro, fenix7pro (Garmin AMOLED & MIP smartwatches)

### 🚀 Companion Web Version
Visit the web companion app for full historical data and expanded metrics:  
👉 [flood.australis.iq](https://flood.australis.iq)

### 📄 License
Open-source under the MIT License.
