using RollsMary.Share.Models;
using RollsMary.Share.OptionItem;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net.NetworkInformation;
using System.Windows;
using System.Windows.Media.Imaging;

namespace RollsMary.Share.Global {

    public static class SysInfo {
        public static string SUPERPWD = "MARCOGOGOGO";

        public static string LANGUAGE = "CHN_T";

        public const int MAX_NUM_OF_HISTORY = 5;
        public const int MAX_NUM_OF_AGENT_HISTORY = 5;
        public const string WCF_USERNAME = "RollsmaryWCFUser";
        public const string WCF_PASSWORD = "@cs7788";

        public static string SysVer = "";

        public static bool IsDownTimeMode = false;

        private static bool __IsAutoInputActionForDev = false;

        private static bool __signalRConnected = false;


        public static bool SignalRConnected {
            get { return __signalRConnected; }
            set { __signalRConnected = value; }
        }

        /// <summary>
        /// 僅為Dev操作時方便，經手人會從App.config自動讀取，有設置以下Key的會自動加上.
        /// </summary>
        public static bool IsAutoInputActionForDev {
            get { return __IsAutoInputActionForDev; }
            set { __IsAutoInputActionForDev = value; }
        }

        /// <summary>
        /// 僅為Dev操作時方便，經手人會從App.config自動讀取，有設置以下Key的會自動加上.
        /// </summary>
        public static string AutoInputActionForDev { get; set; }

        /// <summary>
        /// 僅為Dev操作時方便，授權人會從App.config自動讀取，有設置以下Key的會自動加上.
        /// </summary>
        public static string AutoInputActionAUTHForDev { get; set; }

        private static OptionLst.CommandTypeLst __commandTypeLst;

        public static OptionLst.CommandTypeLst CommandTypeLst {
            get {
                if (__commandTypeLst == null) {
                    __commandTypeLst = new OptionLst.CommandTypeLst();
                }
                return __commandTypeLst;
            }
        }

        private static List<RollsMary.Share.Models.vwCountryModel> __vwCountry = new List<RollsMary.Share.Models.vwCountryModel>();

        public static List<RollsMary.Share.Models.vwCountryModel> vwCountry {
            get {
                return __vwCountry;
            }

            set {
                __vwCountry = value;
            }
        }

        private static List<Option> _RoveCountryMapping = new List<Option>();

        public static List<Option> RoveCountryMapping {
            get {
                return _RoveCountryMapping;
            }
            set {
                _RoveCountryMapping = value;
            }
        }

        private static List<RollsMary.Share.Models.CountryCodeModel> __CountryCode = new List<RollsMary.Share.Models.CountryCodeModel>();

        public static List<RollsMary.Share.Models.CountryCodeModel> CountryCode {
            get {
                return __CountryCode;
            }

            set {
                __CountryCode = value;
            }
        }

        private static List<RollsMary.Share.Models.Option> __LineGrpUsr = new List<RollsMary.Share.Models.Option>();

        public static List<RollsMary.Share.Models.Option> LineGrpUsr {
            get {
                return __LineGrpUsr;
            }

            set {
                __LineGrpUsr = value;
            }
        }

        private static List<mLookupModel> __mLookup = new List<mLookupModel>();
        /// <summary>
        /// 過濾wUserLineGrp的mLookup
        /// </summary>
        public static List<mLookupModel> mLookup {
            get {
                return __mLookup;
            }

            set {
                __mLookup = value;
            }
        }

        private static List<mLookupModel> __mLookupLineGrp = new List<mLookupModel>();
        /// <summary>
        /// 過濾wUserLineGrp
        /// </summary>
        public static List<mLookupModel> mLookupLineGrp {
            get {
                return __mLookupLineGrp;
            }
            set {
                __mLookupLineGrp = value;
            }
        }

        private static List<ChipModel> __chipList = new List<ChipModel>();

        public static List<ChipModel> ChipList {
            get {
                return __chipList;
            }

            set {
                __chipList = value;
            }
        }

        private static List<ChipModel> __chipListAll = new List<ChipModel>();

        public static List<ChipModel> ChipListAll {
            get {
                return __chipListAll;
            }

            set {
                __chipListAll = value;
            }
        }

        //==================================currency===============================================

        // All Currency TO HKD
        private static List<CurrencyModel> __currencyList = new List<CurrencyModel>();

        public static List<CurrencyModel> CurrencyList {
            get {
                return __currencyList;
            }

            set {
                __currencyList = value;
            }
        }

        // All Currency To Diff Currency
        private static List<CurrencyModel> __currencyList_All = null;

        public static List<CurrencyModel> CurrencyList_All {
            get {
                if (__currencyList_All == null) {
                    __currencyList_All = new List<CurrencyModel>();
                    __currencyList_All.Add(new CurrencyModel() { wCName = Resources.Lang.global_txtAll, wCurrCode = "" });
                }
                //return __currencyList_All.Union(__currencyList).ToList();
                return __currencyList_All;
            }

            set { __currencyList_All = value; }
        }

        private static List<RegionModel> __RegionList = null;

        public static List<RegionModel> RegionList {
            get {
                if (__RegionList == null) {
                    __RegionList = new List<RegionModel>();
                    __RegionList.Add(new RegionModel() { wTitle = Resources.Lang.global_txtAll, wCode = "" });
                }
                //return __currencyList_All.Union(__currencyList).ToList();
                return __RegionList;
            }

            set { __RegionList = value; }
        }

        private static List<PaymentMethodModel> __PaymentMethodList = null;

        public static List<PaymentMethodModel> PaymentMethodList {
            get {
                if (__PaymentMethodList == null) {
                    __PaymentMethodList = new List<PaymentMethodModel>();
                    __PaymentMethodList.Add(new PaymentMethodModel() { wTitle = Resources.Lang.global_txtAll, wCode = "" });
                }
                //return __currencyList_All.Union(__currencyList).ToList();
                return __PaymentMethodList;
            }

            set { __PaymentMethodList = value; }
        }

        private static List<mLookupModel> __InTouchIdentityList = null;

        public static List<mLookupModel> InTouchIdentityList {
            get {
                if (__InTouchIdentityList == null) {
                    __InTouchIdentityList = new List<mLookupModel>();
                    __InTouchIdentityList.Add(new mLookupModel() { wTitle = Resources.Lang.global_txtAll, wCode = "" });
                }
                return __InTouchIdentityList;
            }

            set { __InTouchIdentityList = value; }
        }




        //available options of currency in this system
        private static List<CurrencyModel> __sysAvailableCurrencyList = new List<CurrencyModel>();

        public static List<CurrencyModel> SysAvailableCurrencyList {
            get {
                return __sysAvailableCurrencyList;
            }

            set {
                __sysAvailableCurrencyList = value;
            }
        }

        //=================================================================================

        private static List<mLevelSetModel> __mLevelSet = new List<mLevelSetModel>();

        public static List<mLevelSetModel> mLevelSet {
            get {
                return __mLevelSet;
            }
            set {
                __mLevelSet = value;
            }
        }

        private static List<CompShiftModel> __compShift = new List<CompShiftModel>();

        public static List<CompShiftModel> CompShift {
            get {
                return __compShift;
            }

            set {
                __compShift = value;
                OptionLst.CompShiftLst.RefreshData();
            }
        }

        private static List<UcCompanyModel> __ucCompany = new List<UcCompanyModel>();

        public static List<UcCompanyModel> UcCompany {
            get {
                return __ucCompany;
            }

            set {
                __ucCompany = value;
            }
        }

        private static List<mRoleModel> __mRole = new List<mRoleModel>();

        public static List<mRoleModel> mRole {
            get {
                return __mRole;
            }
            set {
                __mRole = value;
            }
        }

        private static List<FunctionSortModel> __functionSortList = new List<FunctionSortModel>();

        public static List<FunctionSortModel> FunctionSortList {
            get {
                return __functionSortList;
            }
            set {
                __functionSortList = value;
            }
        }

        private static List<mSysTableModel> __mSysTable = new List<mSysTableModel>();

        public static List<mSysTableModel> mSysTable {
            get {
                return __mSysTable;
            }
            set {
                __mSysTable = value;
                SetSysTable(__mSysTable.Where(w => w.wType == "SYS").Cast<mSysTableModel>().ToList());
                SetCompCtrlTable(__mSysTable.Where(w => w.wType == "COMP_CTRL").Cast<mSysTableModel>().ToList());
            }
        }

        private static List<SysTableTypeModel> __mSysTableType = new List<SysTableTypeModel>();

        public static List<SysTableTypeModel> mSysTableType {
            get {
                return __mSysTableType;
            }
            set {
                __mSysTableType = value;
            }
        }

        private static List<DepartmentModel> __Department = new List<DepartmentModel>();

        public static List<DepartmentModel> Department {
            get {
                return __Department;
            }

            set {
                __Department = value;
            }
        }

        private static List<mCRMLookupModel> __mCRMLookUp = new List<mCRMLookupModel>();

        public static List<mCRMLookupModel> mCRMLookUp {
            get { return __mCRMLookUp; }
            set { __mCRMLookUp = value; }
        }

        private static List<HotelModel> __Hotel = new List<HotelModel>();

        public static List<HotelModel> Hotel {
            get {
                return __Hotel;
            }

            set {
                __Hotel = value;
            }
        }

        private static List<mServiceCounterModel> __mServiceCounter = new List<mServiceCounterModel>();

        public static List<mServiceCounterModel> mServiceCounter {
            get {
                return __mServiceCounter;
            }

            set {
                __mServiceCounter = value;
            }
        }

        public static void SetCompCtrlTable(List<mSysTableModel> pCompCtrlTable) {
            SysInfo.CompControlDict = new Dictionary<string, string>();
            string _key = "";
            if (pCompCtrlTable != null) {
                foreach (mSysTableModel _st in pCompCtrlTable) {
                    _key = _st.wItemCode + ((_st.wCompNo != 0) ? _st.wCompNo.ToString() : "");
                    if (!SysInfo.CompControlDict.Keys.Contains(_key))
                        SysInfo.CompControlDict.Add(_key, _st.wValue);
                }
            }
        }

        public static void SetSysTable(List<mSysTableModel> pSysTable) {
            SysInfo.SysDict = new Dictionary<string, string>();
            string _key = "";
            if (pSysTable != null) {
                foreach (mSysTableModel _st in pSysTable) {
                    _key = _st.wItemCode + ((_st.wCompNo != 0) ? _st.wCompNo.ToString() : "");
                    if (_st.wItemCode == "COMPANY_GROUP") {
                        LoginInfo.wCompGroup = _st.wValue;
                    } else if (_st.wItemCode == "COMPANY_GROUP_ENG") {
                        LoginInfo.wCompGroupEng = _st.wValue;
                    } else if (_st.wItemCode == "COMPANY_GROUP_ID") {
                        LoginInfo.wCompGroupID = _st.wValue;
                    } else if (_st.wItemCode == "IS_ENABLE_LICENSE") {
                        LoginInfo.wIsEnableLicense = _st.wValue == "Y";
                    } else if (_st.wItemCode == "SUPER_ROLE") {
                        LoginInfo.wSuperRole = _st.wValue;
                    } else if (_st.wItemCode == "EXTERNAL_IP_SITE_1") {
                        LoginInfo.wExternalIPSite1 = _st.wValue;
                    } else if (_st.wItemCode == "EXTERNAL_IP_SITE_2") {
                        LoginInfo.wExternalIPSite2 = _st.wValue;
                    } else if (_st.wItemCode == "PASS_EXPIRY_DAYS") {
                        LoginInfo.wPwdExpiryDays = Convert.ToInt32(_st.wValue);
                    } else if (_st.wItemCode == "ACTIONCODE_EXPIRY_DAYS") {
                        LoginInfo.wACExpiryDays = Convert.ToInt32(_st.wValue);
                    } else if (_st.wItemCode == "IS_CARD_READER_SOUND_ON") {
                        LoginInfo.wIsCardReaderSoundOn = _st.wValue == "Y";
                    } else if (_st.wItemCode == "IS_ENABLE_ELITE") {
                        LoginInfo.wIsEnabledElite = _st.wValue == "Y";
                    } else if (_st.wItemCode == "OPERATE_COMPCOMMRATE") {
                        LoginInfo.wOperateCompCommRate = Convert.ToDecimal(_st.wValue);
                    } else if (_st.wItemCode == "IS_ENABLE_CASHROLLSMS") {
                        LoginInfo.wIsEnableCashRollSMS = _st.wValue == "Y";
                    } else if (_st.wItemCode == "IS_REPORT_BY_WCF") {
                        LoginInfo.wIsReportByWCF = _st.wValue == "Y";
                    } else if (_st.wItemCode == "MANILA_COMP") {
                        LoginInfo.wManilaCompNo = _st.wValue;
                    } else if (_st.wItemCode == "MANILA_LOCGRP") {
                        LoginInfo.wManilaLocationGrp = _st.wValue;
                    } else if (_st.wItemCode == "ALLSELECT_ROLLMODE_COMP") {
                        LoginInfo.wAllSelectRollModeCompNo = _st.wValue;
                    } else if (_st.wItemCode == "SUPERPWD") {
                        SysInfo.SUPERPWD = _st.wValue;
                    } else if (_st.wItemCode == "IS_ENABLE_BTM_API") {
                        LoginInfo.wIsBTM_Api = _st.wValue == "Y";
                    } else if (_st.wItemCode == "IS_OPERATE_NEW_DB_FLOW") {
                        LoginInfo.wIsOperateNewDbFlow = _st.wValue == "Y";
                    } else if (_st.wItemCode == "IS_ENABLE_CRM_AGENT_CONTACT_METHOD") {
                        LoginInfo.wIsCRM_AgentContactMethod = _st.wValue == "Y";
                    } else if (_st.wItemCode == "IS_ENABLE_PLACENOTIFYTRAN_MD") {
                        LoginInfo.wIsPlaceNotifyTranMD = _st.wValue == "Y";
                    }


                    if (!SysInfo.SysDict.Keys.Contains(_key))
                        SysInfo.SysDict.Add(_key, _st.wValue);
                }
            }
        }

        #region CompCtrl / mSysTable->type = 'SYS'

        public static string GetLoginInfoCtrlParam(string pItemCode) {
            if (!SysInfo.CompControlDict.Keys.Contains(pItemCode))
                return "";
            else
                return SysInfo.CompControlDict[pItemCode].ToString();
        }

        public static string GetLoginInfoCtrlParam(string pItemCode, string pLineGrp) {
            if (!string.IsNullOrEmpty(pLineGrp)) {
                pItemCode = pItemCode + "_" + pLineGrp;
            }
            if (!SysInfo.CompControlDict.Keys.Contains(pItemCode))
                return "";
            else
                return SysInfo.CompControlDict[pItemCode].ToString();
        }

        private static Dictionary<string, string> _compControlDict = new Dictionary<string, string>();

        public static Dictionary<string, string> CompControlDict {
            get { return _compControlDict; }
            set {
                _compControlDict = value;
            }
        }

        public static string GetLoginInfoSysParam(string pItemCode) {
            if (!SysInfo.CompControlDict.Keys.Contains(pItemCode))
                return "";
            else
                return SysInfo.CompControlDict[pItemCode].ToString();
        }

        public static string GetLoginInfoSysParam(string pItemCode, string pLineGrp) {
            //2019-03-20 想做一個test mode 去live 測試，只有特定的User(Admin 01權限)才會開啓 
            if (pItemCode == "IS_ENABLE_SCMV3") {
                //Admin 01權限才開啓
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3_IN_TEST_MODE", "") == "Y" && LoginInfo.wRoleCd != "Administrator") {
                    return "N";
                }
            }
            if (!string.IsNullOrEmpty(pLineGrp)) {
                pItemCode = pItemCode + "_" + pLineGrp;
            }
            if (!SysInfo.SysDict.Keys.Contains(pItemCode))
                return "";
            else
                return SysInfo.SysDict[pItemCode].ToString();
        }

        private static Dictionary<string, string> _SysDict = new Dictionary<string, string>();

        /// <summary>
        /// mSysTable->type = 'SYS'
        /// </summary>
        public static Dictionary<string, string> SysDict {
            get { return _SysDict; }
            set { _SysDict = value; }
        }

        #endregion CompCtrl / mSysTable->type = 'SYS'

        private static string __cardReaderName = "";
        public static string CardReaderName { get { return __cardReaderName; } set { __cardReaderName = value; } }
        private static bool __cardReaderInited = false;
        public static bool CardReaderInited { get { return __cardReaderInited; } set { __cardReaderInited = value; } }
        private static bool __cardReaderStaffBusy = false;
        public static bool CardReaderStaffBusy { get { return __cardReaderStaffBusy; } set { __cardReaderStaffBusy = value; } }
        private static bool __cardReaderAgentBusy = false;
        public static bool CardReaderAgentBusy { get { return __cardReaderAgentBusy; } set { __cardReaderAgentBusy = value; } }

        public static string StaffCardID { get; set; }
        public static string StaffCardCode { get; set; }
        public static string StaffCardUser { get; set; }

        private static EliteCustInfoModel __eliteCustInfo = new EliteCustInfoModel();

        public static EliteCustInfoModel EliteCustInfo {
            get {
                return __eliteCustInfo;
            }
            set {
                __eliteCustInfo = value;
            }
        }

        private static bool _isManilaComp;
        private static bool _allSelectRollModeCompNo;

        public static bool IsManilaComp() {
            return IsManilaComp(LoginInfo.wCompNo);
        }

        public static bool IsManilaComp(Int64 _compNo) {
            if (LoginInfo.wManilaCompNo != null) {
                Int64[] _manilaCompNo = LoginInfo.wManilaCompNo.Split(',').Select(x => Int64.Parse(x)).ToArray();
                if (_manilaCompNo.Contains(_compNo))
                    return true;
            }
            return false;
        }

        public static bool IsAllSelectRollModeComp() {
            return IsAllSelectRollModeComp(LoginInfo.wCompNo);
        }

        public static bool IsAllSelectRollModeComp(Int64 _compNo) {
            if (LoginInfo.wAllSelectRollModeCompNo != null) {
                Int64[] _allSelectRollModeCompNo = LoginInfo.wAllSelectRollModeCompNo.Split(',').Select(x => Int64.Parse(x)).ToArray();
                if (_allSelectRollModeCompNo.Contains(_compNo))
                    return true;
            }
            return false;
        }

        private static string __MacAddress;

        public static string MacAddress {
            get {
                if (string.IsNullOrEmpty(__MacAddress)) {
                    foreach (var nic in NetworkInterface.GetAllNetworkInterfaces()) {
                        if (nic.NetworkInterfaceType == NetworkInterfaceType.Ethernet && nic.OperationalStatus == OperationalStatus.Up) {
                            __MacAddress = string.Join(":", nic.GetPhysicalAddress().GetAddressBytes().Select(q => q.ToString("X2")));
                        }
                    }
                }
                return __MacAddress;
            }
        }

        private static List<mTranLogModel> __tranLogTable = new List<mTranLogModel>();

        public static List<mTranLogModel> TranLogTable {
            get {
                return __tranLogTable;
            }

            set {
                __tranLogTable = value;
            }
        }

        public static IVRModel IVR = new IVRModel();

        private static string __HelperPageInfo = "";

        /// <summary>
        /// Only for dev 開發階段查看頁面信息用
        /// </summary>
        public static string HelperPageInfo {
            get { return __HelperPageInfo; }
            set {
                if ((value ?? "").Contains("PopupRemarkView") || (value ?? "").Contains("PopupActionByView")) {
                    return;
                }
                __HelperPageInfo = value;
            }
        }

        public static CiscoModel CiscoIn { get; set; }

        public static CiscoModel CiscoOut { get; set; }

        public static CiscoModel CiscoIOU { get; set; }

        public static CiscoModel CiscoAppIVR { get; set; }

        /// <summary>
        /// Only for dev 開發階段查看最近提示的信息
        /// </summary>
        public static string HelperCurrentMessage { get; set; }

        /// <summary>
        /// Only for dev 開發階段查看最近当前页面的FunctionCd
        /// </summary>
        public static string HelperCurrentFunctionCd { get; set; }

        public static CheckUserActionMode CheckUserActionMode { get; set; }

        private static string _staffCardReaderName = "";

        public static string StaffCardReaderName {
            get {
                return _staffCardReaderName;
            }

            set {
                _staffCardReaderName = value;
            }
        }

        public static bool isManilaLocationGrp(string _locationGrp) {
            string[] _manilaLocationGrp = /*LoginInfo.wManilaLocationGrp*/"".Split(',').ToArray();
            if (_manilaLocationGrp.Contains(_locationGrp))
                return true;

            return false;
        }

        public static string STR_ENDPOINT { get; set; }
        public static string CRM_STR_ENDPOINT { get; set; }
        public static string OP_STR_ENDPOINT { get; set; }

        public static string UPDATETOOLS_ENDPOINT { get; set; }
        public static bool USE_HTTPS { get; set; }

        public static bool IsOK(string msg) {
            return "OK" == (msg ?? string.Empty).ToUpper();
        }

        public static bool isTelbComp() {
            return isTelbComp(LoginInfo.wCompNo);
        }

        public static bool isTelbComp(Int64 _compNo) {
            if ((LoginInfo.wTelbCompNoAvailable ?? "").Contains("|" + _compNo.ToString() + "|"))
                return true;

            return false;
        }

        private static List<ManilaCompRollComboModel> __ManilaCompRollCombo = new List<ManilaCompRollComboModel>();

        public static List<ManilaCompRollComboModel> ManilaCompRollCombo {
            get {
                return __ManilaCompRollCombo;
            }
            set {
                __ManilaCompRollCombo = value;
            }
        }

        private static List<RollComboModel> __RollCombo = new List<RollComboModel>();

        public static List<RollComboModel> RollCombo {
            get {
                //2019-02-20，如果SCMV3 OFF，去除TB, EC, NEB
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "N") {
                    return __RollCombo.Where(w => w.wChipCode != "TB" && w.wChipCode != "EC" && w.wChipCode != "NEB").ToList();
                }

                return __RollCombo;
            }
            set {
                __RollCombo = value;
            }
        }

        private static List<mRollComboModel> __RollComboAll = new List<mRollComboModel>();

        public static List<mRollComboModel> RollComboAll {
            get {
                return __RollComboAll;
            }
            set {
                __RollComboAll = value;
            }
        }
        private static List<mPokerCompanyModel> __PokerCompanyLst;

        public static List<mPokerCompanyModel> PokerCompanyLst {
            get {
                return __PokerCompanyLst;
            }
            set {
                __PokerCompanyLst = value;
            }
        }


        public static string ApplicationPath { get; set; }

        private static bool __isTouchDevice = false;
        public static bool IsTouchDevice { get; set; }

        private static string __RollsMaryForMoniterKey = string.Empty;

        public static string RollsMaryForMoniterKey {
            get {
                if (string.IsNullOrEmpty(__RollsMaryForMoniterKey)) {
                    __RollsMaryForMoniterKey = Guid.NewGuid().ToString();
                }

                return __RollsMaryForMoniterKey;
            }
        }

        private static bool __isCloseAndRelogin = false;

        public static bool IsCloseAndReLogin {
            get { return __isCloseAndRelogin; }
            set { __isCloseAndRelogin = value; }
        }

        private static WindowState __CurrentWindowState = WindowState.Normal;

        public static WindowState CurrentWindowState {
            get { return __CurrentWindowState; }
            set { __CurrentWindowState = value; }
        }

        private static int __RollsMaryLocationLeft = 0;

        public static int RollsMaryLocationLeft {
            get { return __RollsMaryLocationLeft; }
            set { __RollsMaryLocationLeft = value; }
        }

        private static int __RollsMaryLocationTop = 0;

        public static int RollsMaryLocationTop {
            get { return __RollsMaryLocationTop; }
            set { __RollsMaryLocationTop = value; }
        }

        private static int __RollsMaryLocationWidth = 800;

        public static int RollsMaryLocationWidth {
            get { return __RollsMaryLocationWidth; }
            set {
                if (value < 500) {
                    __RollsMaryLocationWidth = 500;
                } else {
                    __RollsMaryLocationWidth = value;
                }
            }
        }

        private static int __RollsMaryLocationHeight = 600;

        public static int RollsMaryLocationHeight {
            get { return __RollsMaryLocationHeight; }
            set {
                if (value < 300) {
                    __RollsMaryLocationHeight = 300;
                } else {
                    __RollsMaryLocationHeight = value;
                }
            }
        }

        public static int MoreThanMaxSearchPanelSeq { get; set; }

        private static bool __AutoCheckFail = false;

        public static bool AutoCheckFail { get { return __AutoCheckFail; } set { __AutoCheckFail = value; } }

        private static List<OptionList> __ReportAccountingOptLst = new List<OptionList>();

        public static List<OptionList> ReportAccountingOptLst {
            get { return __ReportAccountingOptLst; }
            set { __ReportAccountingOptLst = value; }
        }

        private static List<OptionList> __ReportOperateCompOptLst = new List<OptionList>();

        public static List<OptionList> ReportOperateCompOptLst {
            get { return __ReportOperateCompOptLst; }
            set { __ReportOperateCompOptLst = value; }
        }

        private static List<mCreditDaySetModel> __CreditDaySetModelLst = new List<mCreditDaySetModel>();

        public static List<mCreditDaySetModel> CreditDaySetModelLst {
            get { return __CreditDaySetModelLst; }
            set { __CreditDaySetModelLst = value; }
        }

        private static List<mCRMLookupModel> __mCRMDBLookup = new List<mCRMLookupModel>();

        public static List<mCRMLookupModel> mCRMDBLookup {
            get {
                return __mCRMDBLookup;
            }

            set {
                __mCRMDBLookup = value;
            }
        }

        private static List<DeviceModel> __DeviceLst = new List<DeviceModel>();

        public static List<DeviceModel> DeviceLst {
            get { return __DeviceLst; }
            set { __DeviceLst = value; }
        }

        private static Dictionary<String, BitmapImage> __MDAgentTripListStatusIconList;
        public static Dictionary<String, BitmapImage> MDAgentTripListStatusIconList {
            get {
                if (__MDAgentTripListStatusIconList == null) {
                    string resourcePath = @"/RollsMary.Share;Component/Resources/images/Marketing/";
                    //Status:  L = Low =  clock,  H = Hight = waring,  N = None = Person
                    //  RollsMary.Share\Resources\Images\Marketing\icon_md_clock.png,   icon_md_waring.png, icon_md_person.png
                    __MDAgentTripListStatusIconList = new Dictionary<string, BitmapImage>();
                    __MDAgentTripListStatusIconList.Add("N", Func.CreateImage(resourcePath, "icon_md_person.png"));
                    __MDAgentTripListStatusIconList.Add("L", Func.CreateImage(resourcePath, "icon_md_clock.png"));
                    __MDAgentTripListStatusIconList.Add("H", Func.CreateImage(resourcePath, "icon_md_waring.png"));
                }

                return __MDAgentTripListStatusIconList;
            }
        }

        private static Guid __MDAgentTripLastLoadGripMsgGuid = new Guid();
        public static Guid MDAgentTripLastLoadGripMsgGuid {
            get { return __MDAgentTripLastLoadGripMsgGuid; }
            set { __MDAgentTripLastLoadGripMsgGuid = value; }
        }

        public static DateTime? UcMDMthSchdleCurrMth { get; set; }


        private static List<mCountryDtlModel> __CountryDtlModel = new List<mCountryDtlModel>();
        public static List<mCountryDtlModel> CountryDtlModel {
            get {
                return __CountryDtlModel;
            }
            set {
                __CountryDtlModel = value;
            }
        }

        public static string PopupDtlTitle { get; set; }

        public static bool IsTelB { get { return (SysInfo.mSysTable.Where(x => x.wItemCode == "ON_TELB" && x.wCompNo == 0 && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N") == "Y"; } }

        private static List<OptionList> __RptGiftTicketLst = new List<OptionList>();

        public static List<OptionList> RptGiftTicketLst {
            get { return __RptGiftTicketLst; }
            set { __RptGiftTicketLst = value; }
        }


        //private static List<RollsMary.Share.Models.GlDeptModel> __GlDept = new List<RollsMary.Share.Models.GlDeptModel>();

        //public static List<RollsMary.Share.Models.GlDeptModel> GlDept {
        //    get {
        //        return __GlDept;
        //    }

        //    set {
        //        __GlDept = value;
        //    }
        //}

        //private static List<RollsMary.Share.Models.FxMasterModel> __FxMaster = new List<RollsMary.Share.Models.FxMasterModel>();
        //public static List<RollsMary.Share.Models.FxMasterModel> FxMaster {
        //    get {
        //        return __FxMaster;
        //    }

        //    set {
        //        __FxMaster = value;
        //    }
        //}

        //private static List<RollsMary.Share.Models.SysPeriodModel> __SysPeriod = new List<RollsMary.Share.Models.SysPeriodModel>();
        //public static List<RollsMary.Share.Models.SysPeriodModel> SysPeriod {
        //    get {
        //        return __SysPeriod;
        //    }

        //    set {
        //        __SysPeriod = value;
        //    }
        //}
    }
}