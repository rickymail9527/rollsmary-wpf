using System;
using System.Collections.Generic;

namespace RollsMary.Share.Global {

    public static class LoginInfo {
        private static List<RollsMary.Share.Models.RoleFunctionModel> __roleFunctionList = new List<RollsMary.Share.Models.RoleFunctionModel>();

        private static string __wExt = "";

        public static List<RollsMary.Share.Models.RoleFunctionModel> RoleFunctionList {
            get {
                return __roleFunctionList;
            }

            set {
                __roleFunctionList = value;
            }
        }


        #region Main Comp

        public static int wCompMainNo { get; set; }

        public static String wCompMainCName { get; set; }

        public static String wCompMainEName { get; set; }

        public static String wCageMainCodeIn { get; set; }

        public static String wCageMainCode { get; set; }

        public static String wCageMainCName { get; set; }

        public static String wCageMainEName { get; set; }

        public static string wCounterMain { get; set; }

        #endregion



        public static string wLoginGuid { get; set; }

        public static long? wUserRid { get; set; }

        public static bool wIsEnableLicense { get; set; }

        public static string wSuperRole { get; set; }

        public static string wExternalIPSite1 { get; set; }

        public static string wExternalIPSite2 { get; set; }

        public static string wExternalIP { get; set; }

        //public string wMacAddr { get; set; }
        public static string wMachineName { get; set; }

        public static string wMachineCode { get; set; }

        public static string wCompGroup { get; set; }

        public static string wCompGroupEng { get; set; }

        public static string wCompGroupID { get; set; }

        public static string wManilaCompNo { get; set; }

        public static string wManilaLocationGrp { get; set; }

        public static string wAllSelectRollModeCompNo { get; set; }

        private static string __telExt = "";

        public static string TelExt {
            get { return string.IsNullOrEmpty(UsrTelExt) ? __telExt : UsrTelExt; }
            set { __telExt = value; }
        }

        public static string wDevice { get; set; }
        public static bool wIsCardReaderSoundOn { get; set; }

        public static short wRoomId { get; set; }

        public static string wTel { get; set; }

        public static int wCompNo { get; set; }

        public static String wCompCName { get; set; }

        public static String wCompEName { get; set; }

        public static String wCageCodeIn { get; set; }

        public static String wCageCode { get; set; }

        public static String wCageCName { get; set; }

        public static String wCageEName { get; set; }

        public static String wLocation { get; set; }

        public static String wLocationName { get; set; }

        public static String wCurrCode { get; set; }

        public static String wCurrCName { get; set; }

        public static String wCurrEName { get; set; }

        public static int? wCageCount { get; set; }

        public static int? wCurrCount { get; set; }

        public static String wUserId { get; set; }

        public static String wRoleCd { get; set; }

        public static String wUsrSysLang { get; set; }

        public static String wCounter { get; set; }

        public static String wPeriodCodeIn { get; set; }

        public static DateTime? wLoginDateTime { get; set; }

        public static String wNeedCounter { get; set; }

        public static String wYearMth { get; set; }

        public static int? wPrintRow_Roll { get; set; }

        public static int? wPrintRow_Exp { get; set; }

        public static String wCompMainShortName { get; set; }

        public static String wCageMainShortName { get; set; }

        public static String wCompShortName { get; set; }

        public static String wCageShortName { get; set; }

        public static String wRollVer { get; set; }

        public static String wDataMode { get; set; }

        public static DateTime? wDateStartTime { get; set; }

        public static DateTime? wDateEndTime { get; set; }

        public static String wLineGrp { get; set; }

        public static string wPrinterChipI { get; set; }

        public static string wPrinterChipB { get; set; }

        public static string wPrinterRolling { get; set; }

        public static string wPrinterIOU { get; set; }

        public static string wPrinterReport { get; set; }

        public static string wPrinterExp { get; set; }

        public static string wProgramVersion { get; set; }

        public static string wProgramTitle { get; set; }

        public static string wGroupMessage { get; set; }

        public static string wCompMessage { get; set; }

        public static string wLineGrpCompCName { get; set; }

        public static string wLineGrpCompEName { get; set; }

        public static string wCompLocation { get; set; }

        public static string wCompLocationCode { get; set; }

        public static string wCompLocationGrp { get; set; }

        public static string wNotForRolling { get; set; }

        public static string wExtLineGrp { get; set; }

        public static int? wPwdExpiryDays { get; set; }

        public static int? wACExpiryDays { get; set; }

        public static string wSHRDeptHiddenModeOn { get; set; }

        public static string wIsOverseaLocation { get; set; }

        public static bool wIsEnabledElite { get; set; }

        public static decimal wOperateCompCommRate { get; set; }

        public static bool wIsEnableCashRollSMS { get; set; }

        public static string wIVRAgentCodeIn { get; set; }

        public static string wIVRAgentCodeIn_AuthPerson { get; set; }

        public static DateTime? wIVRUpdDt { get; set; }

        public static bool wIsReportByWCF { get; set; }

        public static string wDept { get; set; }

        public static long? wDeptRid { get; set; }

        public static long wTeamRid { get; set; }

        public static string wTeamName { get; set; }

        public static Int16 wUTCZone { get; set; }

        public static string wTimeZoneId { get; set; }

        public static string wCurrCodeAvailable { get; set; }

        public static string wChipCodeAvailable { get; set; }

        public static string wIsMultCurrCode { get; set; }

        public static string wMainCurrCode { get; set; }

        public static string wAdminAccessCode { get; set; }

        public static DateTime? wInputDate { get; set; }

        public static string wInputShift { get; set; }

        public static DateTime? wPlaceDate { get; set; }

        public static string wNeedSync { get; set; }

        public static string wMainOnline { get; set; }

        public static string wSyncNormal { set; get; }

        public static bool wInputPrvMode { set; get; }

        public static bool wNeedRefresh { set; get; }

        public static bool wIsCounter { set; get; }

        public static string wLastMthEndYearMth { get; set; }

        public static string wCurrentIp { get; set; }

        public static string wTelbCompNoAvailable { get; set; }

        public static char? wCheckActionMode { get; set; }

        public static string UsrTelExt { get; set; }

        public static string wPrintoutLang { get; set; }

        public static string wImgUrl { get; set; }

        public static string wExt {
            get { return __wExt; }
            set { __wExt = value; }
        }

        public static bool wIsBTM_Api { get; set; }
        public static bool wIsCRM_AgentContactMethod { get; set; }

        public static string wActionCode { get; set; }

        public static string wCName { get; set; }

        public static bool wIsOffline { get; set; }

        /// <summary>
        /// 取得營運是否用New Db Flow
        /// IS_OPERATE_NEW_DB_FLOW
        /// </summary>
        public static bool wIsOperateNewDbFlow { get; set; }

        // CRM Service Counter
        public static Int64 wServiceCounterRid { get; set; }
        // CRM Service Counter
        public static string wServiceCounterRegionCd { get; set; }

        /// <summary>
        /// 場面管理-> N:現金確認Y:客戶接觸
        /// </summary>
        public static bool wIsPlaceNotifyTranMD { get; set; }
        public static string wIOUCallingList_AgentCodeIn { get; set; }

        public static string wIsMDAgent { get; set; }

        public static long wIOUCallingList_RowID { get; set; }

        public static bool wIsDICJ { get; set; }

    }
}