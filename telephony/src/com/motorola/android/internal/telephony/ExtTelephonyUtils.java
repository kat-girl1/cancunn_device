package com.motorola.android.internal.telephony;

import android.content.Context;
import android.content.SharedPreferences;
import android.os.Build;
import android.os.Handler;
import android.os.PersistableBundle;
import android.os.SystemProperties;
import android.telephony.CarrierConfigManager;
import android.telephony.CellIdentity;
import android.telephony.Rlog;
import android.telephony.SubscriptionManager;
import com.android.internal.telephony.Phone;
import com.android.internal.telephony.SettingsObserver;
import com.android.internal.util.ArrayUtils;
import java.util.Arrays;
import java.util.function.IntPredicate;

/* JADX INFO: loaded from: classes.dex */
public class ExtTelephonyUtils {
    public static final int DATA_RESTRICTION_TYPE_DOMESTIC_ROAMING = 1;
    public static final int DATA_RESTRICTION_TYPE_GSM_ROAMING = 3;
    public static final int DATA_RESTRICTION_TYPE_INTERNATIONAL_ROAMING = 2;
    public static final int DATA_RESTRICTION_TYPE_NONE = 0;
    public static final int DSS_DISABLED = 0;
    public static final int DSS_ENABLED = 1;
    public static final int DSS_NOT_SET = -1;
    public static final int MOTO_SETTINGS_GLOBAL = 0;
    public static final int MOTO_SETTINGS_SECURE = 1;
    public static final int MOTO_SETTINGS_SYSTEM = 2;
    public static final int NR_MODE_AUTO = 0;
    public static final int NR_MODE_DISABLE_NSA = 2;
    public static final int NR_MODE_DISABLE_SA = 1;
    public static final int NR_MODE_DISABLE_UNKNOWN = -1;
    public static final String SIM_SLOT_SELECTED = "SIM_SLOT_SELECTED";
    public static final int UICC_PROVISIONING_STATUS_ACTIVE = 1;
    public static final int UICC_PROVISIONING_STATUS_INACTIVE = 0;
    public static final int UNKNOWN_SLOT = -1;
    public static final int VONR_DISABLED = 0;
    public static final int VONR_ENABLED = 1;
    public static final int VONR_NOT_SET = -1;
    protected Context mContext;
    protected static final boolean DBG = Build.IS_DEBUGGABLE;
    public static final int ESIM_SLOT = getEsimSlotId();
    public static final int PSIM_SLOT = getPsimSlotId();
    private static final int[] NR_ADVANCED_BANDS_ARRAY_DEFAULT = new int[0];

    /* JADX INFO: Access modifiers changed from: private */
    public static /* synthetic */ boolean lambda$getCurrentNRModeDefaultValue$0(int i) {
        return i == 2;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static /* synthetic */ boolean lambda$getCurrentNRModeDefaultValue$1(int i) {
        return i == 1;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static /* synthetic */ boolean lambda$isBandArrayEqual$2(int i) {
        return i != 0;
    }

    public void adjustDSSForSub(int i) {
    }

    public void adjustDSSForSub(int i, Handler handler) {
    }

    public void adjustNRModeForSub(int i) {
    }

    public int getActiveSingleSimSlot() {
        return -1;
    }

    public CsgInfo getCampedCsgInfo() {
        return null;
    }

    public int getCurrentUiccCardProvisioningStatus(int i) {
        return 1;
    }

    public int getDataRoamingSettingsValue(Phone phone, int i, int i2) {
        return i2;
    }

    public boolean getEndcEnabled(int i) {
        return false;
    }

    public String getMotoSettings(Context context, int i, String str) {
        return null;
    }

    public boolean getVoNRSetting(int i) {
        return false;
    }

    public boolean isCarrierForceSingleSim() {
        return false;
    }

    public boolean isEchoLocateEnabledForSubId(int i) {
        return false;
    }

    public boolean isEchoLocateEnabledOnDevice() {
        return false;
    }

    public boolean isIntlSmsGuardEnabled() {
        return false;
    }

    public boolean isSmsDeliveryAckEnabled() {
        return true;
    }

    public boolean isValidNRModeDisabledValue(int i) {
        return i >= 0 && i <= 2;
    }

    public void logv(String str) {
    }

    public boolean migrateVoNRUserSettingIfNecessary(int i) {
        return false;
    }

    public void notifyCellIdentityChange(int i, CellIdentity cellIdentity) {
    }

    public void regMotoNrModeChangedObserver(SettingsObserver settingsObserver, Phone phone, int i) {
    }

    public void registerSIB16CoverageChanged(int i, Handler handler, int i2, Object obj) {
    }

    public void registerTOEInfoChanged(int i, Handler handler, int i2, Object obj) {
    }

    public boolean setActiveSingleSimSlot(int i) {
        return false;
    }

    public void setDataRoamingSettingsValue(Phone phone, int i, int i2) {
    }

    public void setEnabledAdvancedBandList(int i, int[] iArr, int[] iArr2) {
    }

    public void setEndcEnabled(int i, boolean z) {
    }

    public boolean setVoNRSetting(int i, boolean z) {
        return false;
    }

    public void unregisterSIB16CoverageChanged(Handler handler) {
    }

    public void unregisterTOEInfoChanged(Handler handler) {
    }

    public ExtTelephonyUtils(Context context) {
        this.mContext = context;
    }

    public void setEndcEnabled(boolean z) {
        setEndcEnabled(getSubId(), z);
    }

    public boolean getEndcEnabled() {
        return getEndcEnabled(getSubId());
    }

    public int getLastNRModeDisabledDefaultValue(int i) {
        SharedPreferences sharedPreferences = this.mContext.getSharedPreferences("moto_nr_adjustment", 0);
        if (sharedPreferences == null) {
            return -1;
        }
        int i2 = sharedPreferences.getInt("nr_mode_disabled_" + i, -1);
        logd("getLastNRModeDisabledDefaultValue : subId=" + i + ", rtnVal=" + i2);
        return i2;
    }

    /* JADX WARN: Code duplicated, block: B:22:0x0082  */
    public int getCurrentNRModeDefaultValue(int i) {
        int i2;
        CarrierConfigManager carrierConfigManager = (CarrierConfigManager) this.mContext.getSystemService(CarrierConfigManager.class);
        if (carrierConfigManager == null) {
            logv("getCurrentNRModeDefaultValue : CarrierConfigManager not ready.");
            return -1;
        }
        PersistableBundle configForSubId = carrierConfigManager.getConfigForSubId(i);
        if (!CarrierConfigManager.isConfigForIdentifiedCarrier(configForSubId)) {
            logv("getCurrentNRModeDefaultValue : CarrierConfig not loaded for sub" + i);
            return -1;
        }
        int[] intArray = configForSubId.getIntArray("carrier_nr_availabilities_int_array");
        logd("getCurrentNRModeDefaultValue nrAvailabilities = " + Arrays.toString(intArray));
        if (ArrayUtils.isEmpty(intArray)) {
            i2 = -1;
        } else {
            boolean zAnyMatch = Arrays.stream(intArray).anyMatch(new IntPredicate() { // from class: com.motorola.android.internal.telephony.ExtTelephonyUtils$$ExternalSyntheticLambda0
                @Override // java.util.function.IntPredicate
                public final boolean test(int i3) {
                    return ExtTelephonyUtils.lambda$getCurrentNRModeDefaultValue$0(i3);
                }
            });
            boolean zAnyMatch2 = Arrays.stream(intArray).anyMatch(new IntPredicate() { // from class: com.motorola.android.internal.telephony.ExtTelephonyUtils$$ExternalSyntheticLambda1
                @Override // java.util.function.IntPredicate
                public final boolean test(int i3) {
                    return ExtTelephonyUtils.lambda$getCurrentNRModeDefaultValue$1(i3);
                }
            });
            if (zAnyMatch && zAnyMatch2) {
                i2 = 0;
            } else if (zAnyMatch2 && !zAnyMatch) {
                i2 = 1;
            } else if (!zAnyMatch || zAnyMatch2) {
                i2 = -1;
            } else {
                i2 = 2;
            }
        }
        int i3 = configForSubId.getInt("moto_user_default_nr_mode", -1);
        logd("getCurrentNRModeDefaultValue moto_user_default_nr_mode = " + i3);
        if (i2 != -1 && i3 != -1) {
            return i3;
        }
        logv("getCurrentNRModeDefaultValue : sub" + i + ", nrMode = " + i2);
        return i2;
    }

    public void persistUiConfigData(int i, byte[] bArr) {
        SharedPreferences sharedPreferences = this.mContext.getSharedPreferences("moto_nr_adjustment", 0);
        if (sharedPreferences == null) {
            return;
        }
        String string = Arrays.toString(bArr);
        logv("persistUiConfigData : subId = " + i + ", buff = " + string);
        SharedPreferences.Editor editorEdit = sharedPreferences.edit();
        StringBuilder sb = new StringBuilder();
        sb.append("config_ui_data_");
        sb.append(i);
        editorEdit.putString(sb.toString(), string);
        editorEdit.apply();
    }

    public byte[] getUiConfigDataFromPreference(int i) {
        SharedPreferences sharedPreferences = this.mContext.getSharedPreferences("moto_nr_adjustment", 0);
        if (sharedPreferences == null) {
            return null;
        }
        String string = sharedPreferences.getString("config_ui_data_" + i, null);
        if (string == null) {
            return null;
        }
        String[] strArrSplit = string.substring(1, string.length() - 1).split(",");
        int length = strArrSplit.length;
        byte[] bArr = new byte[length];
        for (int i2 = 0; i2 < length; i2++) {
            bArr[i2] = Byte.parseByte(strArrSplit[i2].trim());
        }
        return bArr;
    }

    public boolean isBandArrayEqual(int[] iArr, int[] iArr2) {
        int[] array = Arrays.stream(iArr2).filter(new IntPredicate() { // from class: com.motorola.android.internal.telephony.ExtTelephonyUtils$$ExternalSyntheticLambda2
            @Override // java.util.function.IntPredicate
            public final boolean test(int i) {
                return ExtTelephonyUtils.lambda$isBandArrayEqual$2(i);
            }
        }).toArray();
        Arrays.sort(iArr);
        Arrays.sort(array);
        return Arrays.equals(iArr, array);
    }

    public void persistLastNRModeDisabledDefaultValue(int i, int i2) {
        SharedPreferences sharedPreferences = this.mContext.getSharedPreferences("moto_nr_adjustment", 0);
        if (sharedPreferences == null) {
            return;
        }
        logv("persistLastNRModeDisabledDefaultValue : subId = " + i + ", mode = " + i2);
        SharedPreferences.Editor editorEdit = sharedPreferences.edit();
        StringBuilder sb = new StringBuilder();
        sb.append("nr_mode_disabled_");
        sb.append(i);
        editorEdit.putInt(sb.toString(), i2);
        editorEdit.apply();
    }

    public boolean wasNREnabledAtLastAdjustment(int i) {
        SharedPreferences sharedPreferences = this.mContext.getSharedPreferences("moto_nr_adjustment", 0);
        if (sharedPreferences == null) {
            return false;
        }
        boolean z = sharedPreferences.getBoolean("nr_status_" + i, false);
        logv("wasNREnabledAtLastAdjustment : subId = " + i + ", nrEnabled = " + z);
        return z;
    }

    public void persistNRStatusAdjusted(int i, boolean z) {
        logv("persistNRStatusAdjusted : subId = " + i + ", nrEnabled = " + z);
        SharedPreferences sharedPreferences = this.mContext.getSharedPreferences("moto_nr_adjustment", 0);
        if (sharedPreferences == null) {
            return;
        }
        SharedPreferences.Editor editorEdit = sharedPreferences.edit();
        editorEdit.putBoolean("nr_status_" + i, z);
        editorEdit.apply();
    }

    public int getLastDSSDefaultValue(int i) {
        SharedPreferences sharedPreferences = this.mContext.getSharedPreferences("moto_nr_adjustment", 0);
        if (sharedPreferences == null) {
            return -1;
        }
        int i2 = sharedPreferences.getInt("dss_" + i, -1);
        logd("getLastDSSDefaultValue : subId=" + i + ", rtnVal=" + i2);
        return i2;
    }

    public int getCurrentDSSDefaultValue(int i) {
        CarrierConfigManager carrierConfigManager = (CarrierConfigManager) this.mContext.getSystemService(CarrierConfigManager.class);
        if (carrierConfigManager == null) {
            logv("getCurrentDSSDefaultValue : CarrierConfigManager not ready.");
            return -1;
        }
        PersistableBundle configForSubId = carrierConfigManager.getConfigForSubId(i);
        if (!CarrierConfigManager.isConfigForIdentifiedCarrier(configForSubId)) {
            logv("getCurrentDSSDefaultValue : CarrierConfig not loaded for sub" + i);
            return -1;
        }
        int i2 = configForSubId.getInt("moto_dss_int", -1);
        logd("getCurrentDSSDefaultValue : sub" + i + ", rtnVal = " + i2);
        return i2;
    }

    public void persistLastDSSDefaultValue(int i, int i2) {
        SharedPreferences sharedPreferences = this.mContext.getSharedPreferences("moto_nr_adjustment", 0);
        if (sharedPreferences == null) {
            return;
        }
        logv("persistLastDSSDefaultValue : subId = " + i + ", dss = " + i2);
        SharedPreferences.Editor editorEdit = sharedPreferences.edit();
        StringBuilder sb = new StringBuilder();
        sb.append("dss_");
        sb.append(i);
        editorEdit.putInt(sb.toString(), i2);
        editorEdit.apply();
    }

    public void factoryResetNRAdjustment(int i) {
        SharedPreferences sharedPreferences = this.mContext.getSharedPreferences("moto_nr_adjustment", 0);
        if (sharedPreferences == null) {
            return;
        }
        logv("factoryResetNRAdjustment : subId = " + i);
        SharedPreferences.Editor editorEdit = sharedPreferences.edit();
        editorEdit.remove("nr_status_" + i);
        editorEdit.remove("nr_mode_disabled_" + i);
        editorEdit.remove("dss_" + i);
        editorEdit.apply();
    }

    public int getSubId() {
        return SubscriptionManager.getDefaultSubscriptionId();
    }

    public void logd(String str) {
        Rlog.d("ExtTelephonyUtils", str);
    }

    public void logw(String str) {
        Rlog.w("ExtTelephonyUtils", str);
    }

    public void loge(String str) {
        Rlog.e("ExtTelephonyUtils", str);
    }

    public static class CsgInfo {
        public int mCsgId;
        public String mCsgName;
        public int mRat;

        public CsgInfo() {
        }

        public CsgInfo(int i, int i2, String str) {
            this.mRat = i;
            this.mCsgId = i2;
            this.mCsgName = str;
        }

        public String toString() {
            return "CsgInfo(mRat:" + this.mRat + ", mCSGId:" + this.mCsgId + ", mCSGName:" + this.mCsgName + ")";
        }
    }

    public static class TOEInfo {
        public String operatorAlphaLong;
        public String operatorAlphaShort;
        public String operatorNumeric;

        public TOEInfo(String str, String str2, String str3) {
            this.operatorAlphaShort = str;
            this.operatorAlphaLong = str2;
            this.operatorNumeric = str3;
        }

        public String toString() {
            return "TOEInfo(operatorAlphaShort:" + this.operatorAlphaShort + ", operatorAlphaLong:" + this.operatorAlphaLong + ", operatorNumeric:" + this.operatorNumeric + ")";
        }
    }

    private static int getEsimSlotId() {
        return SystemProperties.getInt("ro.telephony.esim_slot_id", 0);
    }

    private static int getPsimSlotId() {
        return getEsimSlotId() == 0 ? 1 : 0;
    }
}
