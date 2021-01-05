using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models {

    public class SetRequest {
        public string license_key { get; set; }
        public string sys_source { get; set; }
        public string sys_function { get; set; }
        public string agentcodein { get; set; }
        public string agentcodein_auth { get; set; }
        public string guid { get; set; }
        public string dial_code { get; set; }
        public string tel { get; set; }
        public string verify_digits { get; set; }


        public List<TG_SetExpTransfer> TG_SetExpTransfer_Data { get; set; }
        public List<SUN_SetTransferCentre_Preview> SUN_SetTransferCentre_Preview { get; set; }
        public List<SUN_SetTransferCentre_Data> SUN_SetTransferCentre_Data { get; set; }
        public List<SUN_SetIVR_Data> SUN_SetIVR_Data { get; set; }
        public List<SUN_APPIVR_Data> SUN_APPIVR_Data { get; set; }
        public List<SunTrip_SyncExpense_Data> SunTrip_SyncExpense_Data { get; set; }
        public List<BTM_SubmitExpense_Data> BTM_SubmitExpense_Data { get; set; }

        public List<SetAuthAccess_Data> SetAuthAccess_Data { get; set; }
        public List<SetAgentAuth_Data> SetAgentAuth_Data { get; set; }

        //2019-06-17 個人化 (OP#30231, 股東下線管理 API)

        /// <summary>
        /// SC1.1.7 SetAgentProfileOverdueMarkerSet 下線過期出碼通知
        /// </summary>
        public List<AgentProfile_OverdueMarkerSet_Data> AgentProfile_OverdueMarkerSet_Data { get; set; }

        /// <summary>
        /// SC1.1.8 SetAgentProfileConditionSet 下線戶口條件設定
        /// </summary>
        public List<AgentProfile_ConditionSet_Data> AgentProfile_ConditionSet_Data { get; set; }

        /// <summary>
        /// SC1.1.9  SetAgentProfileCommSet 佣金設定
        /// </summary>
        public List<AgentProfile_CommSet_Data> AgentProfile_CommSet_Data { get; set; }

        /// <summary>
        /// SC1.1.10  SetAgentProfileCommSetLocation 佣金設定-地区 Set
        /// </summary>
        public List<AgentProfile_CommSetLocation_Data> AgentProfile_CommSetLocation_Data { get; set; }


        /// <summary>
        /// SC1.1.11 SetAgentProfileCommSetComp 佣金設定-公司 Set
        /// </summary>
        public List<AgentProfile_CommSetComp_Data> AgentProfile_CommSetComp_Data { get; set; }

        /// <summary>
        /// SC1.1.12  SetAgentProfileCommSetCurrCode  佣金設定-貨幣 Set
        /// </summary>
        public List<AgentProfile_CommSetCurrCode_Data> AgentProfile_CommSetCurrCode_Data { get; set; }

        /// <summary>
        /// SC1.1.13  SetAgentProfileBPlayRatio B仔佔成
        /// </summary>
        public List<AgentProfile_BPlayRatio_Data> AgentProfile_BPlayRatio_Data { get; set; }

        /// <summary>
        /// SC1.1.14 SetAgentProfileBPlayRatioComp B仔佔成-地區
        /// </summary>
        public List<AgentProfile_BPlayRatioComp_Data> AgentProfile_BPlayRatioComp_Data { get; set; }

        /// <summary>
        /// SC1.1.15 SetAgentProfileSelfConditionSet 下線獨立戶口設置 （本戶口設定）
        /// </summary>
        public List<AgentProfile_SelfConditionSet_Data> AgentProfile_SelfConditionSet_Data { get; set; }
        /// <summary>
        /// SC1.1.16 SetAgentProfileDownConditionSet 下線獨立戶口設置 （下線戶口設定)
        /// </summary>
        public List<AgentProfile_DownConditionSet_Data> AgentProfile_DownConditionSet_Data { get; set; }

        /// <summary>
        /// SC1.1.17 SetAgentProfileHoldChipTran 凍結下線存款
        /// </summary>
        public List<AgentProfile_HoldChipTran_Data> AgentProfile_HoldChipTran_Data { get; set; }

        /// <summary>
        /// SC1.1.18 SetAgentProfileCancelHoldChipTran 凍結下線存款 (取消)
        /// </summary>
        public List<AgentProfile_CancelHoldChipTran_Data> AgentProfile_CancelHoldChipTran_Data { get; set; }

        /// <summary>
        /// SC1.1.19 SetAgentProfileSetEnableAppsSetting 股東是否可在APP進行修改
        /// </summary>
        public List<AgentProfile_EnableAppsSetting_Data> AgentProfile_EnableAppsSetting_Data { get; set; }

        /// <summary>
        /// SC1.1.20 SetAgentProfileCreditSet 下線獨立戶口設置 （批額設定）
        /// </summary>
        public List<AgentProfile_CreditSet_Data> AgentProfile_CreditSet_Data { get; set; }


        public SetRequest() {
            TG_SetExpTransfer_Data = new List<TG_SetExpTransfer>();
            SUN_SetTransferCentre_Preview = new List<SUN_SetTransferCentre_Preview>();
            SUN_SetTransferCentre_Data = new List<SUN_SetTransferCentre_Data>();
            SUN_SetIVR_Data = new List<SUN_SetIVR_Data>();
            SUN_APPIVR_Data = new List<SUN_APPIVR_Data>();
            SunTrip_SyncExpense_Data = new List<SunTrip_SyncExpense_Data>();
            BTM_SubmitExpense_Data = new List<BTM_SubmitExpense_Data>();

            SetAuthAccess_Data = new List<SetAuthAccess_Data>();
            SetAgentAuth_Data = new List<SetAgentAuth_Data>();

            //2019-06-17 個人化 (OP#30231, 股東下線管理 API)
            AgentProfile_OverdueMarkerSet_Data = new List<AgentProfile_OverdueMarkerSet_Data>();
            AgentProfile_ConditionSet_Data = new List<AgentProfile_ConditionSet_Data>();
            AgentProfile_CommSet_Data = new List<AgentProfile_CommSet_Data>();
            AgentProfile_CommSetLocation_Data = new List<AgentProfile_CommSetLocation_Data>();
            AgentProfile_CommSetComp_Data = new List<AgentProfile_CommSetComp_Data>();
            AgentProfile_CommSetCurrCode_Data = new List<AgentProfile_CommSetCurrCode_Data>();
            AgentProfile_BPlayRatio_Data = new List<AgentProfile_BPlayRatio_Data>();
            AgentProfile_BPlayRatioComp_Data = new List<AgentProfile_BPlayRatioComp_Data>();
            AgentProfile_SelfConditionSet_Data = new List<AgentProfile_SelfConditionSet_Data>();
            AgentProfile_DownConditionSet_Data = new List<AgentProfile_DownConditionSet_Data>();
            AgentProfile_HoldChipTran_Data = new List<AgentProfile_HoldChipTran_Data>();
            AgentProfile_CancelHoldChipTran_Data = new List<AgentProfile_CancelHoldChipTran_Data>();
            AgentProfile_EnableAppsSetting_Data = new List<AgentProfile_EnableAppsSetting_Data>();
            AgentProfile_CreditSet_Data = new List<AgentProfile_CreditSet_Data>();
        }
    }
    public class TG_SetExpTransfer {
        //一熊KEY
        public string referenceNo { get; set; }
        public string wAgentCodeIn { get; set; }
        public int wAmount { get; set; }
        public string wCurrCode { get; set; }
        public string wCompNo { get; set; }
        public string wDesc { get; set; }
        public string wGUID { get; set; }
    }

    public class SUN_SetTransferCentre_Preview {
        public string wAgentCodeIn { get; set; }
        public string wLocation { get; set; }
        public string wCurrCode { get; set; }
        public decimal wAmount { get; set; }
    }

    public class SUN_SetTransferCentre_Data {
        public string wAgentCodeIn { get; set; }
        public string wCName { get; set; }

        public string wAgentCodeIn_auth { get; set; }
        public string wCName_auth { get; set; }

        public string wCurrCode { get; set; }
        public decimal wAmount { get; set; }

        public List<SUN_SetTransferCentre_Sub_Data> Sub_Data { get; set; }

        public SUN_SetTransferCentre_Data() {
            Sub_Data = new List<SUN_SetTransferCentre_Sub_Data>();
        }
    }
    public class SUN_SetTransferCentre_Sub_Data {
        public string wAgentCodeIn { get; set; }
        public string wCName { get; set; }

        public string wCurrCode { get; set; }
        public decimal wAmount { get; set; }

        public string wLocation { get; set; }

    }

    public class SUN_APPIVR_Data {
        public string Ext_In { get; set; }
        public string Ext_Out { get; set; }
        public string Device { get; set; }
        public string action { get; set; }
    }

    public class SUN_SetIVR_Data {
        public string wAgentCodeIn { get; set; }
        public string wIVR_Old { get; set; }
        public string wIVR_New { get; set; }
        public string wIVR_Confirm { get; set; }
    }

    public class SetResetOTP {
        public string license_key { get; set; }
        public string sys_source { get; set; }
        public long wRequestID { get; set; }
    }

    public class SunTrip_SyncExpense_Data {
        public string operation { get; set; }

        public long refundAcsRowId { get; set; }

        public long acsRowId { get; set; }

        public string dataSource { get; set; }

        public int compNo { get; set; }

        public string agentCodeIn { get; set; }

        public string customerName { get; set; }

        public DateTime debitDate { get; set; }

        public DateTime expenseDatetime { get; set; }

        public string type { get; set; }

        public int unit { get; set; }

        public Decimal unitPrice { get; set; }

        public string voucherNo { get; set; }
        public string referenceNo { get; set; }

        public Decimal debitAmount { get; set; }

        public Decimal expenseAmount { get; set; }

        public string remark { get; set; }

        public string expCategory { get; set; }

        public string shopName { get; set; }

        public string productDetail { get; set; }

        public string currCode { get; set; }
    }

    public class BTM_SubmitExpense_Data {

        public string agent_codein { get; set; }
        public string btm_card_no { get; set; }
        public string location { get; set; }
        public string currency { get; set; }
        public Decimal amount { get; set; }
        public string tx_type { get; set; }
        public string pos_position { get; set; }
        public string exp_remarks { get; set; }
        public string token { get; set; }

    }

    public class SetAuthAccess_Data {
        public string AgentCodeInAuth { get; set; }
        //  public string pLst { get; set; }
        public List<SUNTrip_GetAuthPermissionDataModel> Lst { get; set; }
    }

    public class SUNTrip_GetAuthPermissionDataModel {
        public string wType { get; set; }
        public string wValue { get; set; }
    }

    public class SetAgentAuth_Data {
        public string pAgentCodeIn { get; set; }
        public string pName { get; set; }
        public string pNickName { get; set; }        
        public string pAgentType { get; set; }
        public string pAuthIdentity { get; set; }
        public string pTelCode { get; set; }
        public string pTel { get; set; }
        public string pIdCardType { get; set; }
        public string pIdCardNo { get; set; }
        public string pIdCardPhoto { get; set; }
        public char pSex { get; set; }
        public string pLang { get; set; }
        public DateTime? pIdExpireDate { get; set; }
        //  public string pLst { get; set; }
        public List<SUNTrip_GetAuthPermissionDataModel> Lst { get; set; }
    }

    //2019-06-17 個人化 (OP#30231, 股東下線管理 API)
    public class AgentProfile_OverdueMarkerSet_Data {

        public string AgentCodeIn { get; set; }
        public string IsOverdueMarkerNotify { get; set; }
        public int IOUOverdueDay { get; set; }
        public decimal OverIOUAmt { get; set; }
        public string IsChipBNotify { get; set; }
        public string IsReturnIOUNotify { get; set; }
        public string IsCashInRolling { get; set; }
    }

    public class AgentProfile_ConditionSet_Data {

        public string AgentCodeIn { get; set; }
        public int MarkerReturnDay { get; set; }
        public string IsMappingAssistantContact { get; set; }
        public string IsReceiveCashCheckInSMS { get; set; }
        //public string IsReceiveCashCheckOutSMS { get; set; }
        public string IsReceivePromoSMS { get; set; }
    }

    public class AgentProfile_CommSet_Data {

        public string AgentCodeIn { get; set; }
        public string ProfileTranType { get; set; }
        public List<SetAgentProfileCommSetCommListModel> CommList { get; set; }

    }
    public class SetAgentProfileCommSetCommListModel {
        public string RollTypeGroup { get; set; }
        public string UseAdvanced { get; set; }
        public decimal CommRateNextMonth { get; set; }
    }

    public class AgentProfile_CommSetLocation_Data {

        public string AgentCodeIn { get; set; }
        public string ProfileTranType { get; set; }
        public string RollTypeGroup { get; set; }
        public string UseAdvanced { get; set; }
        public List<SetAgentProfileCommSetLocationCommListModel> CommList { get; set; }

    }
    public class SetAgentProfileCommSetLocationCommListModel {
        public string LocationGrp { get; set; }
        public string UseAdvancedLoc { get; set; }
        public decimal? CommRateNextMonth { get; set; }
        public string HavePoint { get; set; }
    }

    public class AgentProfile_CommSetComp_Data {

        public string AgentCodeIn { get; set; }
        public string ProfileTranType { get; set; }
        public string RollTypeGroup { get; set; }
        public string UseAdvanced { get; set; }
        public string LocationGrp { get; set; }
        public List<SetAgentProfileCommSetCompCommListModel> CommList { get; set; }
    }
    public class SetAgentProfileCommSetCompCommListModel {
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public string UseAdvancedComp { get; set; }
        public decimal? CommRateNextMonth { get; set; }
        public string HavePoint { get; set; }
    }

    public class AgentProfile_CommSetCurrCode_Data {

        public string AgentCodeIn { get; set; }
        public string ProfileTranType { get; set; }
        public string RollTypeGroup { get; set; }
        public string UseAdvanced { get; set; }
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public List<SetAgentProfileCommSetCurrCodeCommListModel> CommList { get; set; }
    }
    public class SetAgentProfileCommSetCurrCodeCommListModel {
        public string CurrCode { get; set; }
        public string UseAdvancedCurrCode { get; set; }
        public decimal? CommRateNextMonth { get; set; }
        public string HavePoint { get; set; }
    }

    public class AgentProfile_BPlayRatio_Data {

        public string AgentCodeIn { get; set; }
        public string ProfileTranType { get; set; }
        public string UseAdvanced { get; set; }
        public List<SetAgentProfileBPlayRatioCommListModel> CommList { get; set; }
    }
    public class SetAgentProfileBPlayRatioCommListModel {
        public string LocationGrp { get; set; }
        public string UseAdvancedLoc { get; set; }
        public string CanBPlayMaxRatio { get; set; }
    }

    public class AgentProfile_BPlayRatioComp_Data {

        public string AgentCodeIn { get; set; }
        public string ProfileTranType { get; set; }
        public string LocationGrp { get; set; }
        public string UseAdvanced { get; set; }
        public List<SetAgentProfileBPlayRatioCompCommListModel> CommList { get; set; }
    }
    public class SetAgentProfileBPlayRatioCompCommListModel {
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public string UseAdvancedComp { get; set; }
        public string CanBPlayMaxRatio { get; set; }
    }


    public class AgentProfile_SelfConditionSet_Data {

        public string AgentCodeIn { get; set; }
        public string IsDefaultSetting { get; set; }
        public string IsBeforeMarkerNotify { get; set; }
        public string IsMappingAssistantContact { get; set; }
        public string IsChipIOrCashNotify { get; set; }
        public string IsReceiveCashCheckInSMS { get; set; }
        // public string IsReceiveCashCheckOutSMS { get; set; }
        public string IsReceivePromoSMS { get; set; }
    }

    public class AgentProfile_DownConditionSet_Data {

        public string AgentCodeIn { get; set; }
        public string IsDefaultSetting { get; set; }
        public string IsBeforeMarkerNotify { get; set; }
        public decimal CreditAmt { get; set; }
        public string CreditStatus { get; set; }
        public string IsHoldCredit { get; set; }
        public int MarkerReturnDay { get; set; }
        public string IsMappingAssistantContact { get; set; }
        public string IsChipIOrCashNotify { get; set; }
        public string IsReceiveCashCheckInSMS { get; set; }
        // public string IsReceiveCashCheckOutSMS { get; set; }
        public string IsReceivePromoSMS { get; set; }
    }


    public class AgentProfile_HoldChipTran_Data {
        public string AgentCodeIn { get; set; }
        public string HoldType { get; set; }
        public string ExpiryType { get; set; }
        public DateTime ExpiryDate { get; set; }
        public string CurrCode { get; set; }
        public decimal HoldChipAmt { get; set; }
        public string LoginAgentCodeIn { get; set; }
    }

    public class AgentProfile_CancelHoldChipTran_Data {
        public long RowID { get; set; }
    }

    public class AgentProfile_EnableAppsSetting_Data {
        public string AgentCodeIn { get; set; }
        public string EnableAppsSetting { get; set; }
    }


    public class AgentProfile_CreditSet_Data {
        public string AgentCodeIn { get; set; }
        public List<SetAgentProfileCreditSetListModel> List { get; set; }
    }
    public class SetAgentProfileCreditSetListModel {
        public string CurrCode { get; set; }
        public decimal CreditAmtTemp { get; set; }
        public string CreditStatus { get; set; }
    }



    public class GetUsrSMSGroupSetModel {
        public long RowID { get; set; }
        public string wSMSGrp { get; set; }
        public string wAgentCodeIn { get; set; }
        public System.Nullable<long> wCustomerRid { get; set; }
        public string wOutputType { get; set; }
        public char wStatus { get; set; }
        public string RecordState { get; set; }
        public long wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
    }

    public class GetUsrSMSTel_ByUserModel {
        public long RowID { get; set; }
        public string wAgentCodeIn { get; set; }
        public System.Nullable<long> wCustomerRid { get; set; }
        public string wType { get; set; }
        public string wUserLineGrp { get; set; }
        public string wDialCode { get; set; }
        public string wTel { get; set; }
        public string wSMSGrp { get; set; }
        public string wManageLvlAgentCodeIn { get; set; }
        public int wSeq { get; set; }
        public string wCountryCode { get; set; }
        public string RecordState { get; set; }
        public long wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
    }


    public class BaseJsonModel {
        public string TestMode { get; set; }
        public string NonceToken { get; set; }
        public string LastUpdDT { get; set; }
        public string UpdDataSource { get; set; }
        public string UpdDataAction { get; set; }
        public string SysRemark { get; set; }
        public long UpdBy { get; set; }
        public string ReturnResultSet { get; set; }
    }

    public class SetBlackListImportBaseJson : BaseJsonModel {
        public int  TotalClearData { get; set; }
        public DateTime? ClearDataMaxDateTime { get; set; }
    }
}