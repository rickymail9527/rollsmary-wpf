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
        public List<SUN_SetTransferCentre_Data> SUN_SetTransferCentre_Data { get; set; }
        public List<SUN_SetIVR_Data> SUN_SetIVR_Data { get; set; }
        public List<SUN_APPIVR_Data> SUN_APPIVR_Data { get; set; }
        public List<SunTrip_SyncExpense_Data> SunTrip_SyncExpense_Data { get; set; }
        public List<BTM_SubmitExpense_Data> BTM_SubmitExpense_Data { get; set; }
        public List<AgentProfile_NotifyBeforeDueDate_Data> AgentProfile_NotifyBeforeDueDate_Data { get; set; }
        public List<AgentProfile_DnAgentProfile_Data> AgentProfile_DnAgentProfile_Data { get; set; }
        public List<AgentProfile_OverdueApproval_Data> AgentProfile_OverdueApproval_Data { get; set; }
        public List<AgentProfile_DefaultSet_Data> AgentProfile_DefaultSet_Data { get; set; }
        public List<AgentProfile_CallPeriod_Data> AgentProfile_CallPeriod_Data { get; set; }
        public List<AgentProfile_AgentCustCredit_Data> AgentProfile_AgentCustCredit_Data { get; set; }

        public List<SetAuthAccess_Data> SetAuthAccess_Data { get; set; }
        public List<SetAgentAuth_Data> SetAgentAuth_Data { get; set; }



        public SetRequest() {
            TG_SetExpTransfer_Data = new List<TG_SetExpTransfer>();
            SUN_SetTransferCentre_Data = new List<SUN_SetTransferCentre_Data>();
            SUN_SetIVR_Data = new List<SUN_SetIVR_Data>();
            SUN_APPIVR_Data = new List<SUN_APPIVR_Data>();
            SunTrip_SyncExpense_Data = new List<SunTrip_SyncExpense_Data>();
            BTM_SubmitExpense_Data = new List<BTM_SubmitExpense_Data>();
            AgentProfile_NotifyBeforeDueDate_Data = new List<AgentProfile_NotifyBeforeDueDate_Data>();
            AgentProfile_DnAgentProfile_Data = new List<AgentProfile_DnAgentProfile_Data>();
            AgentProfile_OverdueApproval_Data = new List<AgentProfile_OverdueApproval_Data>();
            AgentProfile_DefaultSet_Data = new List<AgentProfile_DefaultSet_Data>();
            AgentProfile_CallPeriod_Data = new List<AgentProfile_CallPeriod_Data>();
            AgentProfile_AgentCustCredit_Data = new List<AgentProfile_AgentCustCredit_Data>();

            SetAuthAccess_Data = new List<SetAuthAccess_Data>();
            SetAgentAuth_Data = new List<SetAgentAuth_Data>();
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
    }

    public class BTM_SubmitExpense_Data {

        public string agent_codein { get; set; }
        public string btm_card_no { get; set; }
        public string currency { get; set; }
        public Decimal amount { get; set; }
        public string tx_type { get; set; }
        public string pos_position { get; set; }
        public string exp_remarks { get; set; }
        public string token { get; set; }

    }

    public class AgentProfile_NotifyBeforeDueDate_Data {
        public string AgentCodeIn { get; set; }
        public int NotifyDay { get; set; }

    }

    public class AgentProfile_DnAgentProfile_Data {
        public string AgentCodeIn { get; set; }
        public string UseDefaultSet { get; set; }
        public string CallBeforeIOU { get; set; }
        public decimal CreditAmt { get; set; }
        public int CreditDay { get; set; }
        public string NotifyRollingCash { get; set; }
        public string ReceivePromoSMS { get; set; }
        public string AllowChipInvoice { get; set; }
        public string AllowWithdrawWin { get; set; }
    }

    public class AgentProfile_OverdueApproval_Data {
        public string AgentCodeIn { get; set; }
        public string EnableOverdueApproval { get; set; }
        public int ConditionOverdueDay { get; set; }
        public decimal ConditionOverAmout { get; set; }
        public string ApproveRolling { get; set; }
        public string ApproveWithdrawal { get; set; }
    }

    public class AgentProfile_DefaultSet_Data {
        public string AgentCodeIn { get; set; }
        public string CallBeforeIOU { get; set; }
        public string NotifyRollingCash { get; set; }
        public string ReceivePromoSMS { get; set; }
        public string AllowChipInvoice { get; set; }
        public string AllowWithdrawWin { get; set; }
        public decimal CreditAmt { get; set; }
        public int CreditDay { get; set; }
        public decimal MthEndComm { get; set; }
        public decimal MthEndSharePoint { get; set; }
        public decimal MthEndNoSharePoint { get; set; }

    }

    public class AgentProfile_CallPeriod_Data {
        public long CallPeriodRID { get; set; }
        public string AgentCodeIn { get; set; }
        public string AuthAgentCodeIn { get; set; }
        public char TelStatus { get; set; }
        public char RecStatus { get; set; }
        public long UsrSMSTelRID { get; set; }
        public string WeekDayList { get; set; }
        public TimeSpan StartTime { get; set; }
        public TimeSpan EndTime { get; set; }

    }

    public class AgentProfile_AgentCustCredit_Data {
        public string AgentCodeIn { get; set; }
        public string LocationGrp { get; set; }
        public long CustomerRID { get; set; }
        public decimal CustCreditAmount { get; set; }
        public DateTime ExpiryDate { get; set; }
        public char IsDelete { get; set; }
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

    public class GetUsrSMSGroupSetModel {
        public long RowID { get; set; }
        public string wSMSGrp { get; set; }
        public string wAgentCodeIn { get; set; }
        public System.Nullable<long> wCustomerRid { get; set; }
        public string wOutputType { get; set; }
        public char wStatus { get; set; }
        public string RecordState { get; set; }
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
    }
}