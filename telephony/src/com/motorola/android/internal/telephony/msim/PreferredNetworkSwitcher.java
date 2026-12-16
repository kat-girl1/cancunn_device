package com.motorola.android.internal.telephony.msim;

import android.content.Context;
import android.os.AsyncResult;
import android.os.Build;
import android.os.Handler;
import android.os.Message;
import android.os.ParcelUuid;
import android.os.SystemProperties;
import android.provider.Settings;
import android.telephony.RadioAccessFamily;
import android.telephony.Rlog;
import android.telephony.SubscriptionInfo;
import android.telephony.SubscriptionManager;
import android.telephony.TelephonyManager;
import com.android.internal.telephony.MultiSimSettingController;
import com.android.internal.telephony.Phone;
import com.android.internal.telephony.PhoneFactory;
import com.android.internal.telephony.satellite.SatelliteSessionController;
import com.android.internal.telephony.subscription.SubscriptionManagerService;
import com.android.internal.telephony.uicc.IccCardApplicationStatus;
import com.android.internal.telephony.uicc.IccCardStatus;
import com.android.internal.telephony.uicc.UiccCard;
import com.android.internal.telephony.uicc.UiccCardApplication;
import com.android.internal.telephony.uicc.UiccController;
import com.motorola.android.internal.telephony.ExtTelephonyUtils;
import java.util.Iterator;
import java.util.List;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.function.Consumer;
import java.util.function.Predicate;
import java.util.stream.Collectors;

/* JADX INFO: loaded from: classes.dex */
public class PreferredNetworkSwitcher extends Handler {
    public static final int NETWORK_AUTO_SWITCH_STATUS_INVALID_SIM_STATE = -5;
    public static final int NETWORK_AUTO_SWITCH_STATUS_IN_AIRPLANE_MODE = -2;
    public static final int NETWORK_AUTO_SWITCH_STATUS_IN_CALL = -4;
    public static final int NETWORK_AUTO_SWITCH_STATUS_IN_ECM = -3;
    public static final int NETWORK_AUTO_SWITCH_STATUS_IN_PROGRESS = -6;
    public static final int NETWORK_AUTO_SWITCH_STATUS_STARTED = 0;
    public static final int NETWORK_AUTO_SWITCH_STATUS_UNKNOWN_ERROR = -1;
    private int m2GPhoneId;
    private int m2GSubId;
    private int mAdvancedPhoneId;
    private int mAdvancedSub;
    private Context mContext;
    private SubscriptionManagerService mSubMgrSrv;
    private UiccController mUiccCtrl;
    protected static final boolean DBG = Build.IS_DEBUGGABLE;
    private static AtomicBoolean mInProcess = new AtomicBoolean(false);
    private static PreferredNetworkSwitcher sInstance = null;
    private int mRetryCount = 5;
    Phone[] mPhones = new Phone[TelephonyManager.getDefault().getPhoneCount()];

    private PreferredNetworkSwitcher(Context context) {
        this.mContext = context;
        int i = 0;
        while (true) {
            Phone[] phoneArr = this.mPhones;
            if (i < phoneArr.length) {
                phoneArr[i] = PhoneFactory.getPhone(i);
                i++;
            } else {
                Rlog.d("PreferredNetworkSwitcher", "PreferredNetworkSwitcher mPhones.length=" + this.mPhones.length);
                this.mUiccCtrl = UiccController.getInstance();
                this.mSubMgrSrv = SubscriptionManagerService.getInstance();
                return;
            }
        }
    }

    public static PreferredNetworkSwitcher getInstance(Context context) {
        if (sInstance == null) {
            sInstance = new PreferredNetworkSwitcher(context);
        }
        return sInstance;
    }

    public boolean isWorkingInProcess() {
        return mInProcess.get();
    }

    public int setDefaultDataSubIdWithNwAutoSwitch(int i) {
        if (mInProcess.get()) {
            Rlog.d("PreferredNetworkSwitcher", "setNetworkTypeAutoSwitch: in process now");
            return -6;
        }
        int defaultDataSubscriptionId = SubscriptionManager.getDefaultDataSubscriptionId();
        if (defaultDataSubscriptionId != -1 && i == defaultDataSubscriptionId) {
            Rlog.d("PreferredNetworkSwitcher", "DDS has been set on subId " + i + ". Ignore.");
            return 0;
        }
        SubscriptionInfo activeSubscriptionInfo = this.mSubMgrSrv.getActiveSubscriptionInfo(i, this.mContext.getOpPackageName(), this.mContext.getAttributionTag());
        if (activeSubscriptionInfo != null && activeSubscriptionInfo.isOpportunistic() && activeSubscriptionInfo.getGroupUuid() != null) {
            Rlog.e("PreferredNetworkSwitcher", "DDS cannot be set on grouped Opportunistic subId " + i);
            return -5;
        }
        this.mAdvancedSub = i;
        this.mAdvancedPhoneId = this.mSubMgrSrv.getPhoneId(i);
        mInProcess.set(true);
        for (int i2 = 0; i2 < this.mPhones.length; i2++) {
            try {
                if (i2 != this.mAdvancedPhoneId) {
                    this.m2GPhoneId = i2;
                    break;
                }
            } catch (Exception e) {
                Rlog.e("PreferredNetworkSwitcher", "Exception happened during setNetworkTypeAutoSwitch: " + e);
                mInProcess.set(false);
                throw e;
            }
        }
        this.m2GSubId = this.mSubMgrSrv.getSubId(this.m2GPhoneId);
        Rlog.d("PreferredNetworkSwitcher", "setNetworkTypeAutoSwitch: m3GSub=" + this.mAdvancedPhoneId + ", m2GSub=" + this.m2GPhoneId);
        int i3 = this.mAdvancedPhoneId;
        if (i3 >= 0 && i3 <= this.mPhones.length - 1) {
            UiccCard uiccCard = this.mUiccCtrl.getUiccCard(i3);
            if (uiccCard != null && uiccCard.getCardState() == IccCardStatus.CardState.CARDSTATE_PRESENT) {
                if (!isSubActive(i)) {
                    Rlog.d("PreferredNetworkSwitcher", "setNetworkTypeAutoSwitch: sub " + this.mAdvancedPhoneId + " is not active");
                    mInProcess.set(false);
                    return -5;
                }
                UiccCardApplication uiccCardApplication = this.mUiccCtrl.getUiccCardApplication(this.mAdvancedPhoneId, 1);
                if (uiccCardApplication == null) {
                    Rlog.d("PreferredNetworkSwitcher", "setNetworkTypeAutoSwitch: can not find app on " + this.mAdvancedPhoneId);
                    mInProcess.set(false);
                    return -5;
                }
                if (IccCardApplicationStatus.AppState.APPSTATE_READY != uiccCardApplication.getState()) {
                    Rlog.d("PreferredNetworkSwitcher", "setNetworkTypeAutoSwitch: app on " + this.mAdvancedPhoneId + " is not ready");
                    mInProcess.set(false);
                    return -5;
                }
                if (isAirplaneModeOn()) {
                    Rlog.d("PreferredNetworkSwitcher", "setNetworkTypeAutoSwitch: Device in airplane mode.");
                    mInProcess.set(false);
                    return -2;
                }
                if (!isCallStateIdle()) {
                    Rlog.d("PreferredNetworkSwitcher", "setNetworkTypeAutoSwitch: Device in active call.");
                    mInProcess.set(false);
                    return -4;
                }
                if (isInECM()) {
                    Rlog.d("PreferredNetworkSwitcher", "setNetworkTypeAutoSwitch: Device in Emergency Call mode.");
                    mInProcess.set(false);
                    return -3;
                }
                Phone[] phoneArr = this.mPhones;
                if (phoneArr.length == 1) {
                    Rlog.d("PreferredNetworkSwitcher", "Set dds on single SIM device, no need to switch PNT.");
                    sendMessage(Message.obtain(this, 6));
                } else {
                    phoneArr[this.mAdvancedPhoneId].getAllowedNetworkTypesBitmask(Message.obtain(this, 7));
                }
                return 0;
            }
            Rlog.d("PreferredNetworkSwitcher", "setNetworkTypeAutoSwitch: card " + this.mAdvancedPhoneId + " is not present");
            mInProcess.set(false);
            return -5;
        }
        Rlog.d("PreferredNetworkSwitcher", "setNetworkTypeAutoSwitch: sub " + this.mAdvancedPhoneId + " is not valid");
        mInProcess.set(false);
        return -5;
    }

    void preferredNetworkSwitchEnd() {
        mInProcess.set(false);
        removeMessages(6);
        this.mRetryCount = 5;
        setAndEnableDDSAndHandleOthers(this.mAdvancedSub);
    }

    @Override // android.os.Handler
    public void handleMessage(Message message) {
        Rlog.d("PreferredNetworkSwitcher", "msg.what=" + message.what);
        int i = message.what;
        if (i == 0) {
            Rlog.d("PreferredNetworkSwitcher", "preferred network type switch start");
            if (SubscriptionManager.isUsableSubscriptionId(this.m2GSubId)) {
                this.mPhones[this.m2GPhoneId].setAllowedNetworkTypes(0, this.mPhones[this.m2GPhoneId].getDefaultNetworkModeForSecondarySim(), Message.obtain(this, 2));
                return;
            } else {
                Rlog.d("PreferredNetworkSwitcher", "2G subid is invalid ");
                this.mPhones[this.m2GPhoneId].getAllowedNetworkTypesBitmask(Message.obtain(this, 3));
                return;
            }
        }
        switch (i) {
            case 2:
                if (((AsyncResult) message.obj).exception == null) {
                    this.mPhones[this.m2GPhoneId].getAllowedNetworkTypesBitmask(Message.obtain(this, 3));
                } else if (!isSubActive(this.m2GSubId)) {
                    Rlog.d("PreferredNetworkSwitcher", "The card is not activated, continue get preferred network type for sub " + this.m2GPhoneId);
                    this.mPhones[this.m2GPhoneId].getAllowedNetworkTypesBitmask(Message.obtain(this, 3));
                } else {
                    Rlog.d("PreferredNetworkSwitcher", "error to set 2G only on " + this.m2GPhoneId);
                    int i2 = this.mRetryCount;
                    this.mRetryCount = i2 + (-1);
                    if (i2 > 0) {
                        sendMessageDelayed(obtainMessage(0), SatelliteSessionController.DEMO_MODE_SATELLITE_STAY_AT_LISTENING_MILLIS);
                    } else {
                        preferredNetworkSwitchEnd();
                    }
                }
                break;
            case 3:
                AsyncResult asyncResult = (AsyncResult) message.obj;
                if (asyncResult.exception == null) {
                    Rlog.d("PreferredNetworkSwitcher", "m2GSub=" + this.m2GPhoneId + ", type=" + RadioAccessFamily.getNetworkTypeFromRaf(((int[]) asyncResult.result)[0]));
                    this.mPhones[this.mAdvancedPhoneId].setAllowedNetworkTypes(0, this.mPhones[this.mAdvancedPhoneId].getDefaultPreferredNetworkTypeForPrimarySIM(), Message.obtain(this, 4));
                } else {
                    Rlog.d("PreferredNetworkSwitcher", "error to set 2g network type on m2GSub=" + this.m2GPhoneId);
                    int i3 = this.mRetryCount;
                    this.mRetryCount = i3 + (-1);
                    if (i3 > 0) {
                        sendMessageDelayed(obtainMessage(0), SatelliteSessionController.DEMO_MODE_SATELLITE_STAY_AT_LISTENING_MILLIS);
                    } else {
                        preferredNetworkSwitchEnd();
                    }
                }
                break;
            case 4:
                if (((AsyncResult) message.obj).exception == null) {
                    this.mPhones[this.mAdvancedPhoneId].getAllowedNetworkTypesBitmask(Message.obtain(this, 5));
                } else {
                    Rlog.d("PreferredNetworkSwitcher", "error to set advanced network on " + this.mAdvancedPhoneId);
                    int i4 = this.mRetryCount;
                    this.mRetryCount = i4 + (-1);
                    if (i4 > 0) {
                        sendMessageDelayed(obtainMessage(0), SatelliteSessionController.DEMO_MODE_SATELLITE_STAY_AT_LISTENING_MILLIS);
                    } else {
                        preferredNetworkSwitchEnd();
                    }
                }
                break;
            case 5:
                AsyncResult asyncResult2 = (AsyncResult) message.obj;
                if (asyncResult2.exception == null) {
                    int i5 = ((int[]) asyncResult2.result)[0];
                    Rlog.d("PreferredNetworkSwitcher", "m3GSub=" + this.mAdvancedPhoneId + ", type=" + RadioAccessFamily.getNetworkTypeFromRaf(i5) + " ntb=" + i5);
                    if (i5 == this.mPhones[this.mAdvancedPhoneId].getDefaultPreferredNetworkTypeForPrimarySIM()) {
                        Rlog.d("PreferredNetworkSwitcher", "success to set 3g on " + this.mAdvancedPhoneId);
                        preferredNetworkSwitchEnd();
                    } else {
                        Rlog.d("PreferredNetworkSwitcher", "not desired advanced network type on " + this.mAdvancedPhoneId);
                        preferredNetworkSwitchEnd();
                    }
                } else {
                    Rlog.d("PreferredNetworkSwitcher", "error to set advanced network on " + this.mAdvancedPhoneId);
                    int i6 = this.mRetryCount;
                    this.mRetryCount = i6 + (-1);
                    if (i6 > 0) {
                        sendMessageDelayed(obtainMessage(0), SatelliteSessionController.DEMO_MODE_SATELLITE_STAY_AT_LISTENING_MILLIS);
                    } else {
                        preferredNetworkSwitchEnd();
                    }
                }
                break;
            case 6:
                preferredNetworkSwitchEnd();
                break;
            case 7:
                Rlog.d("PreferredNetworkSwitcher", "Check switch PNT is needed");
                AsyncResult asyncResult3 = (AsyncResult) message.obj;
                if (asyncResult3.exception == null) {
                    int i7 = ((int[]) asyncResult3.result)[0];
                    int networkTypeFromRaf = RadioAccessFamily.getNetworkTypeFromRaf(i7);
                    long defaultPreferredNetworkTypeForPrimarySIM = this.mPhones[this.mAdvancedPhoneId].getDefaultPreferredNetworkTypeForPrimarySIM();
                    int radioAccessFamily = this.mPhones[this.mAdvancedPhoneId].getRadioAccessFamily();
                    if (radioAccessFamily == 0) {
                        Rlog.d("PreferredNetworkSwitcher", "Set dds directly when modemRaf is unknown");
                        preferredNetworkSwitchEnd();
                    } else {
                        long j = ((long) radioAccessFamily) & defaultPreferredNetworkTypeForPrimarySIM;
                        int iCompare = RadioAccessFamily.compare(i7, j);
                        Rlog.d("PreferredNetworkSwitcher", "dds phoneId=" + this.mAdvancedPhoneId + ", type=" + networkTypeFromRaf + " ntb=" + i7 + " default=" + defaultPreferredNetworkTypeForPrimarySIM + " modemRaf=" + radioAccessFamily + " filterRaf=" + j + " ret=" + iCompare);
                        if (iCompare >= 0) {
                            Rlog.d("PreferredNetworkSwitcher", "No need to switch PNT");
                            preferredNetworkSwitchEnd();
                        } else {
                            Rlog.d("PreferredNetworkSwitcher", "Start to switch PNT");
                            sendMessage(Message.obtain(this, 0));
                        }
                    }
                } else {
                    Rlog.d("PreferredNetworkSwitcher", "error to get dds network type on dds=" + this.mAdvancedPhoneId + " mRetryCount=" + this.mRetryCount);
                    int i8 = this.mRetryCount;
                    this.mRetryCount = i8 + (-1);
                    if (i8 > 0) {
                        this.mPhones[this.mAdvancedPhoneId].getAllowedNetworkTypesBitmask(Message.obtain(this, 7));
                    } else {
                        preferredNetworkSwitchEnd();
                    }
                }
                break;
        }
    }

    private boolean isSubActive(int i) {
        boolean z;
        List<SubscriptionInfo> activeSubscriptionInfoList = this.mSubMgrSrv.getActiveSubscriptionInfoList(this.mContext.getOpPackageName(), null, true);
        if (activeSubscriptionInfoList == null) {
            return false;
        }
        Iterator<SubscriptionInfo> it = activeSubscriptionInfoList.iterator();
        while (true) {
            if (!it.hasNext()) {
                z = false;
                break;
            }
            if (it.next().getSubscriptionId() == i) {
                Rlog.d("PreferredNetworkSwitcher", "isSubActive, found active sub " + i);
                z = true;
                break;
            }
        }
        ExtTelephonyUtils extTelephonyUtils = PhoneFactory.getExtTelephonyUtils();
        if (!z || extTelephonyUtils == null || 1 == extTelephonyUtils.getCurrentUiccCardProvisioningStatus(i)) {
            return z;
        }
        Rlog.d("PreferredNetworkSwitcher", "isSubActive, sim is disabled, subId=" + i);
        return false;
    }

    private boolean isAirplaneModeOn() {
        return Settings.Global.getInt(this.mContext.getContentResolver(), "airplane_mode_on", 0) != 0;
    }

    private boolean isCallStateIdle() {
        TelephonyManager telephonyManagerFrom = TelephonyManager.from(this.mContext);
        int simCount = telephonyManagerFrom.getSimCount();
        for (int i = 0; i < simCount; i++) {
            if (telephonyManagerFrom.getCallState(this.mSubMgrSrv.getSubId(i)) != 0) {
                return false;
            }
        }
        return true;
    }

    private boolean isInECM() {
        return Boolean.parseBoolean(SystemProperties.get("ril.cdma.inecmmode"));
    }

private void setAndEnableDDSAndHandleOthers(final int i) {
    this.mSubMgrSrv.setDefaultDataSubId(i);

    final TelephonyManager telephonyManagerFrom =
            TelephonyManager.from(this.mContext);

    telephonyManagerFrom.setDataEnabled(i, true);

    Rlog.d("PreferredNetworkSwitcher",
            "Set as DDS and enabled mobile data for sub " + i);

    MultiSimSettingController.getInstance()
            .setUserDataEnabledForGroup(i, true);

    final ParcelUuid groupUuid =
            this.mSubMgrSrv.getSubscriptionInfo(i).getGroupUuid();

    List<Integer> list = this.mSubMgrSrv
            .getActiveSubscriptionInfoList(
                    this.mContext.getOpPackageName(),
                    this.mContext.getAttributionTag(), true)
            .stream()
            .filter(subscriptionInfo ->
                    subscriptionInfo.getGroupUuid() == null
                    || !subscriptionInfo.getGroupUuid().equals(groupUuid))
            .map(SubscriptionInfo::getSubscriptionId)
            .filter(subId -> subId != i)
            .collect(Collectors.toList());

    list.forEach(subId ->
            telephonyManagerFrom.setDataEnabled(subId, false));

    Rlog.d("PreferredNetworkSwitcher",
            "Disabled mobile data for subs " + list);
}

}
