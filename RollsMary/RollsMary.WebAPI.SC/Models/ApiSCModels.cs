using Newtonsoft.Json;
using RollsMary.Share.Helper;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SC.Models {

    //1.1 Set Request ID
    public class SC_SetRequestID : WsMsg {
        public long RequestID { get; set; }
        public int wMsgNo { get; set; }
        public string verify_digits { get; set; }
    }

    public class SC_SetRequestIDV2 : WsMsg {
        public long RequestID { get; set; }
        public int wMsgNo { get; set; }
        public string verify_digits { get; set; }
        public string sctoken { get; set; }
    }


    public class SC_SetRequestID_Dtl : WsMsg {
        public long RequestID { get; set; }
        public int wMsgNo { get; set; }
        public string verify_digits { get; set; }
        public string sys_source { get; set; }
        public string sys_function { get; set; }
        public string agentcodein { get; set; }
        public string agentcode { get; set; }
        public string agentcname { get; set; }
        public decimal amount { get; set; } = 0;
        public string curr_code { get; set; } = "HKD";
        public string dial_code { get; set; } = "";
        public string phone_no { get; set; } = "";
        public string sys_source_theme { get; set; }
    }

    //1.2 Set Verify All Type of Password (One Time and IVR password)
    public class SetVerifyAllPassLst {
        public string license_key { get; set; }
        public string sys_source { get; set; }
        public string sys_function { get; set; }

        public long wRequestID { get; set; }
        public string wOneTimePassword { get; set; }
        public string wIVRPassword { get; set; }
        public string wIVRPasswordNew { get; set; }
        public string wNotifyUrl { get; set; }
    }

    public class SetVerifyAllPassLst_Ext {
        public string sctoken { get; set; }
        public string wIVRPassword { get; set; }
    }

    public class SC_SetVerifyAllPass : WsMsg {
        public string wStatus { get; set; }
        public string wStatusMsg { get; set; }
        public int wMsgNo { get; set; }
        public string wRtnStr { get; set; }

    }

    //1.3 Set Reset Request ID's OTP
    public class SC_SetResetOTP : WsMsg {
        public int wMsgNo { get; set; }

    }


    // 1.4 Get Request ID Remain time
    public class SC_GetRequestIDRemainTime : WsMsg {
        public int RemainTime { get; set; }
        public int wMsgNo { get; set; }

    }

    // 2.1 Get Service Counter(CRM) 服務櫃台
    public class SC_GetServiceCounterRtn : WsMsg {
        public List<SC_GetServiceCounter_Data> data { get; set; }
        public int wMsgNo { get; set; }
        public override void Reset() {
            base.Reset();
            data = new List<SC_GetServiceCounter_Data>();
        }

    }
    public class SC_GetServiceCounter_Data {
        public long wServiceCounterRid { get; set; }
        public string wName { get; set; }
        public int wSeqNo { get; set; }
    }

    // 2.2 Get RollsMary Department
    public class SC_GetDepartmentRtn : WsMsg {
        public List<SC_GetDepartment_Data> data { get; set; }
        public int wMsgNo { get; set; }
        public override void Reset() {
            base.Reset();
            data = new List<SC_GetDepartment_Data>();
        }

    }
    public class SC_GetDepartment_Data {
        public string wCode { get; set; }
        public string wName { get; set; }
        public int wSeqNo { get; set; }
    }

    // 2.3 Get RollsMary User List
    public class SC_GetUserListRtn : WsMsg {
        public List<SC_GetUserList_Data> data { get; set; }
        public int wMsgNo { get; set; }
        public override void Reset() {
            base.Reset();
            data = new List<SC_GetUserList_Data>();
        }

    }
    public class SC_GetUserList_Data {
        public long wUsrRid { get; set; }
        public string wADAccount { get; set; }
        public string wName { get; set; }
        public string wDeptCd { get; set; }
    }

    // 2.4 Get Advice Type and Sub Type List
    public class SC_GetAdviceTypeRtn : WsMsg {
        public List<SC_AdviceTypeList_Data> Type_data { get; set; }
        public int wMsgNo { get; set; }
        public override void Reset() {
            base.Reset();
            Type_data = new List<SC_AdviceTypeList_Data>();
        }

    }
    public class SC_AdviceTypeList_Data {
        public string wTypeCode { get; set; }
        public string wTypeName { get; set; }
        public List<SC_AdviceSubTypeList_Data> SubType_data { get; set; }
    }

    public class SC_AdviceSubTypeList_Data {
        public string wSubTypeCode { get; set; }
        public string wSubTypeName { get; set; }
    }

    // 2.5 Get Tasksheet Type and Sub Type List
    public class SC_GetTaskSheetTypeRtn : WsMsg {
        public List<SC_TaskSheetTypeList_Data> Type_data { get; set; }
        public int wMsgNo { get; set; }
        public override void Reset() {
            base.Reset();
            Type_data = new List<SC_TaskSheetTypeList_Data>();
        }
    }
    public class SC_TaskSheetTypeList_Data {
        public string wTypeCode { get; set; }
        public string wTypeName { get; set; }
        public string wDepartmentCode { get; set; }
        public string wDepartmentName { get; set; }
        public List<SC_TaskSheetSubTypeList_Data> SubType_data { get; set; }
    }

    public class SC_TaskSheetSubTypeList_Data {
        public string wSubTypeCode { get; set; }
        public string wSubTypeName { get; set; }
    }

    // 2.6 Get RollsMary Company List
    public class SC_GetCompanyListRtn : WsMsg {
        public List<SC_GetCompanyList_Data> data { get; set; }
        public int wMsgNo { get; set; }
        public override void Reset() {
            base.Reset();
            data = new List<SC_GetCompanyList_Data>();
        }

    }
    public class SC_GetCompanyList_Data {
        public int wCompNo { get; set; }
        public string wName { get; set; }
        public int wSortSeq { get; set; }
    }

    // 3.1 Set Group Advice And Requirement (CRM) 集團意見及需求
    public class SC_SetGrpAdviceAndReqRtn : WsMsg {
        public List<SC_SetGrpAdviceReq_Data> data { get; set; }
        public int wMsgNo { get; set; }
        public SC_SetGrpAdviceAndReqRtn() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<SC_SetGrpAdviceReq_Data>();
        }
    }
    public class SC_SetGrpAdviceReq_Data {
        public string wDataSetName { get; set; }
        public long wRefRowID { get; set; }
        public string wResponseType { get; set; }
    }

    // 2.7 Get Complaint Type and Channel(CRM)
    public class SC_GetComplaintTypeAndChannelRtn : WsMsg {
        public List<SC_GetComplaintTypeAndChannel_Data> data { get; set; }
        public int wMsgNo { get; set; }
        public override void Reset() {
            base.Reset();
            data = new List<SC_GetComplaintTypeAndChannel_Data>();
        }

    }
    public class SC_GetComplaintTypeAndChannel_Data {
        public string wType { get; set; }
        public string wCode { get; set; }
        public string wName { get; set; }
    }

    // 2.8 Get Group Advice And Requirement (CRM) 取集團意見及需求
    public class GetGrpAdviceAndReqRtn : WsMsg {
        public List<AdviceReqList_Data> Advice_Req_Data { get; set; }
        public List<TaskSheetList_Data> TaskSheet_Data { get; set; }
        public int wMsgNo { get; set; }
        public override void Reset() {
            base.Reset();
            Advice_Req_Data = new List<AdviceReqList_Data>();
            TaskSheet_Data = new List<TaskSheetList_Data>();
        }

    }
    public class AdviceReqList_Data {
        public long RowID { get; set; }
        public string wAim { get; set; }
        public DateTime wDate { get; set; }
        public char wIsHighPriority { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wReceivedDeptCd { get; set; }
        public long wReceivedBy { get; set; }
        public string wType { get; set; }
        public string wSubType { get; set; }
        public string wContent { get; set; }
        public string wAdviceStatus { get; set; }
    }
    public class TaskSheetList_Data {
        public long RowID { get; set; }
        public long wCounterRid { get; set; }
        public string wDeptCd { get; set; }
        public DateTime? wDate { get; set; }
        public string wTaskType { get; set; }
        public string wSubTaskType { get; set; }
        public string wRelateAgentCodeIn { get; set; }
        public char wIsInhouse { get; set; }
        public string wContent { get; set; }
        public string wRemark { get; set; }
        public long wFollowUpBy { get; set; }
        public long wUpdBy { get; set; }
        public string wTaskSheetStatus { get; set; }
    }

    // 2.9 Get Complaint And Follow (CRM) 取投訴及跟進
    public class GetComplaintAndFollowRtn : WsMsg {
        public List<ComplaintList_Data> Complaint_Data { get; set; }
        public List<FollowList_Data> Follow_Data { get; set; }
        public int wMsgNo { get; set; }
        public override void Reset() {
            base.Reset();
            Complaint_Data = new List<ComplaintList_Data>();
            Follow_Data = new List<FollowList_Data>();
        }
    }
    public class ComplaintList_Data {
        public long RowID { get; set; }
        public DateTime wTranDt { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wComplainantName { get; set; }
        public string wComplainantNickname { get; set; }
        public string wComplainantTitle { get; set; }
        public string wComplainantTel { get; set; }
        public string wType { get; set; }
        public string wChannel { get; set; }
        public long wReceivedBy { get; set; }
        public string wReceivedDeptCd { get; set; }
        public string wReceivedLocation { get; set; }
        public long wComplaintBy { get; set; }
        public string wComplainDeptCd { get; set; }
        public string wComplainLocation { get; set; }
        public int wComplainCompNo { get; set; }
        public string wContent { get; set; }
        public string wComplaintStatus { get; set; }
        public string wCancelRemark { get; set; }
        public long wUpdBy { get; set; }
        public string wRefNo { get; set; }
        public string wIntroduction { get; set; }
    }
    public class FollowList_Data {
        public long RowID { get; set; }
        public DateTime? wTranDt { get; set; }
        public long wFollowBy { get; set; }
        public string wFollowDeptCd { get; set; }
        public string wContent { get; set; }
        public string wSolveContent { get; set; }
        public string wPreventContent { get; set; }
        public char wStatus { get; set; }
        public long wUpdBy { get; set; }
    }


    // 3.2 Set Complaint And Follow (CRM) 投訴及跟進記錄
    public class SC_SetComplaintAndFollowRtn : WsMsg {
        public List<SC_SetComplaintAndFollow_Data> data { get; set; }
        public int wMsgNo { get; set; }
        public SC_SetComplaintAndFollowRtn() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<SC_SetComplaintAndFollow_Data>();
        }
    }
    public class SC_SetComplaintAndFollow_Data {
        public string wDataSetName { get; set; }
        public long wRefRowID { get; set; }
        public string wResponseType { get; set; }
    }

    // 10.1 GetCaller Info
    public class SC_GetCallerInfoRtn {
        public string wAgentCodeIn { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wAgentCode { get; set; }
        public string wCName { get; set; }
        public string wNickName { get; set; }
        public int wMsgNo { get; set; }
        public string wMsg { get; set; }
    }

    public class SC_GetCompPerformanceInfoRtn : WsMsg {
        public int wMsgNo { get; set; }
        public List<SC_GetCompPerformanceInfoData> wData { get; set; }
    }

    public class SC_GetCompPerformanceInfoOverviewRtn : WsMsg {
        public int wMsgNo { get; set; }
        public List<SC_GetCompPerformanceInfoOverviewData> wData { get; set; }
    }

    public class SC_GetCompPerformanceInfoData {
        public int? wRowNum { get; set; }
        public int? wRollTableCompNo { get; set; }
        public decimal? wRollTableAmt { get; set; }
        public decimal? wRollTablePercent { get; set; }
        public int? wRoll_CCompNo { get; set; }
        public decimal? wRoll_CAmt { get; set; }
        public decimal? wRoll_CPercent { get; set; }
        public int? wDailyInPlaceTimeCompNo { get; set; }
        public decimal? wDailyInPlaceTimeAmt { get; set; }
        public decimal? wDailyInPlaceTimePercent { get; set; }
        public int? wAvgWorkingHourCompNo { get; set; }
        public decimal? wAvgWorkingHourAmt { get; set; }
        public decimal? wAvgWorkingHourPercent { get; set; }
        public int? wAgentCntCompNo { get; set; }
        public int? wAgentCntAmt { get; set; }
        public decimal? wAgentCntPercent { get; set; }
        public int? wRollTranCntCompNo { get; set; }
        public int? wRollTranCntAmt { get; set; }
        public decimal? wRollTranCntPercent { get; set; }
        public int? wWinLossCompNo { get; set; }
        public decimal? wWinLossAmt { get; set; }
        public decimal? wWinLossPercent { get; set; }
        public int? wRollCNYCompNo { get; set; }
        public decimal? wRollCNYAmt { get; set; }
        public decimal? wRollCNYPercent { get; set; }
        public int? wAgentCntCNYCompNo { get; set; }
        public int? wAgentCntCNYAmt { get; set; }
        public decimal? wAgentCntCNYPercent { get; set; }
        public int? wRollTranCntCNYCompNo { get; set; }
        public int? wRollTranCntCNYAmt { get; set; }
        public decimal? wRollTranCntCNYPercent { get; set; }
        public int? wBookingCntCompNo { get; set; }
        public int? wBookingCntAmt { get; set; }
        public decimal? wBookingCntPercent { get; set; }
    }

    public class SC_GetCompPerformanceInfoOverviewData {
        public int? wRowNum { get; set; }
        public string wLocation { get; set; }
        public int? wCompNo { get; set; }
        public decimal? wRolling { get; set; }
        public decimal? wWinLoss { get; set; }
        public decimal? wWinLossRatio { get; set; }
        public decimal? wRollingLastMth { get; set; }
        public decimal? wRollingPercent { get; set; }
        public decimal? wTargetAmt { get; set; }
    }

    public class GetBTMRequestData : WsMsg {
        public string wCurrCode { get; set; }
        public decimal wAmount { get; set; }

    }


    public class SC_GetAgentInfo : WsMsg {
        public string AgentCName { get; set; }
        public string AgentCode { get; set; }

    }

    public class SC_GetAgentInfoRt : WsMsg {
        public string AgentCodeIn { get; set; }
    }

    public class SetApiAuthLogRt : WsMsg {
        public long RequestID { get; set; }
        public string ProcessID { get; set; }
        public string QueryStr { get; set; }
    }

    public class SetApiAuthLogRp : WsMsg {

    }

    /*
    //1.2 Set Expense Transfer
    public class SetExpTransferLst {
        public string license_key { get; set; }
        public List<SetExpTransfer> data { get; set; }

        public SetExpTransferLst() {
            data = new List<SetExpTransfer>();
        }
    }
    public class SetExpTransfer {
        public string wAgentCodeIn { get; set; }
        public int wAmount { get; set; }
        public string wCurrCode { get; set; }
        public string wCompNo { get; set; }
        public string wDesc { get; set; }
        public long wGUID { get; set; }
    }
    public class RequestRtn : WsMsg {
        public int wMsgNo { get; set; }
        public RequestRtn() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
        }
    }
    */
    /*
    public class CreditLimitLst : WsMsg {
        public decimal total_given_credit { get; set; }
        public decimal total_used_credit { get; set; }
        public decimal total_overdue_credit { get; set; }
        public List<CreditLimit> data { get; set; }

        public CreditLimitLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<CreditLimit>();
        }
    }

    public class CreditLimit {
        public string line_group { get; set; }
        public decimal line_given_credit { get; set; }
        public decimal line_used_credit { get; set; }
        public decimal line_overdue_credit { get; set; }
    }
    */
    /*
    // 1.1   Agent Profile - 概況
    public class AgentInfo : RollsMary.Data.Helpers.WsMsg {
        public string AgentCodeIn { get; set; }
        public string AgentCode { get; set; }
        public string AgentCName { get; set; }
        public string AccountType { get; set; }
        public string IsShare { get; set; }
        public string IsHighDeposit { get; set; }
        public string IsMthInterest { get; set; }
        public string IsNewAcct { get; set; }
        public string IsDirectCreditAcc { get; set; }
        public string IsExpTerminate { get; set; }
        public string IsIOUTerminate { get; set; }
        public string IsCommTerminate { get; set; }
        public string FollowGroup { get; set; }
        public List<AgentInfo_PlaceStatus> place { get; set; }
        public List<AgentInfo_Auth> auth { get; set; }


        public AgentInfo() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            place = new List<AgentInfo_PlaceStatus>();
            auth = new List<AgentInfo_Auth>();
        }
    }

    public class AgentInfo_PlaceStatus {
        //public string AgentCodeIn { get; set; }
        public int CompNo { get; set; }
        public string CompCName { get; set; }
    }

    public class AgentInfo_Auth {
        //public string AgentCodeIn { get; set; }
        //public string AgentCode { get; set; }
        public string AuthCName { get; set; }
        public string NickName { get; set; }
        public string AuthIdentity { get; set; }
        public string AccountType { get; set; }
        public string TelSMS { get; set; }
        public DateTime? BirthDate { get; set; }
        public char Sex { get; set; }
        public string Address { get; set; }
    }

    // 1.1   Agent Profile - 架構
    public class AgentLevelLst : RollsMary.Data.Helpers.WsMsg {

        public List<AgentLvl> data { get; set; }
        public AgentLevelLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<AgentLvl>();
        }
    }

        public class AgentLvl {
            public string AgentCodeIn { get; set; }
            public string AgentCode { get; set; }
            public string AgentCName { get; set; }
            public int AgentLevel { get; set; }
            public string AccountType { get; set; }
            public string IsShare { get; set; }
            public string IsHighDeposit { get; set; }
            public string IsMthInterest { get; set; }
        }
    */
}

/*
    // 1.1   Agent Profile - 轉碼數
    public class AgentInfo_RollingByMonthsLst : RollsMary.Data.Helpers.WsMsg {

        public List<RollingByMonths> Rolling { get; set; }
        public List<RollingByMonths> RollingCash { get; set; }
        public AgentInfo_RollingByMonthsLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        Rolling = new List<RollingByMonths>();
        RollingCash = new List<RollingByMonths>();
    }
    }

    public class RollingByMonths {
        //public string AgentCodeIn { get; set; }
        //public string AgentCode { get; set; }
        //public string AgentCName { get; set; }
        public string Year { get; set; }
        public string Month { get; set; }
        public string CurrCode { get; set; }
        //public string RollTypeCode { get; set; }
        public decimal Rolling_GroupTotal {
            get {
                return Rolling + Rolling_DownLv;
            }
        }
        public decimal Rolling { get; set; }
        public decimal Rolling_DownLv { get; set; }
}

    // 1.1   Agent Profile - 輸贏數
    public class AgentInfo_WinLossByMonthsLst : RollsMary.Data.Helpers.WsMsg {

        public List<WinLossByMonths> data { get; set; }
        public AgentInfo_WinLossByMonthsLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<WinLossByMonths>();
        }
    }

    public class WinLossByMonths {
        //public string AgentCodeIn { get; set; }
        //public string AgentCode { get; set; }
        //public string AgentCName { get; set; }
        public string Year { get; set; }
        public string Month { get; set; }
        public string CurrCode { get; set; }
        public decimal WinLoss_GroupTotal {
            get {
                return WinLoss + WinLoss_DownLv;
            }
        }
        public decimal WinLoss { get; set; }
        public decimal WinLoss_DownLv { get; set; }
}

// 1.2 Gaming Floor company List
public class CompanyLst : RollsMary.Data.Helpers.WsMsg {

    public List<Company> data { get; set; }
    public CompanyLst() {
        this.Reset();
    }

    public override void Reset() {
        base.Reset();
        data = new List<Company>();
    }
}

public class Company {
    public int CompNo { get; set; }
    public string Location { get; set; }
    public string CompanyCName { get; set; }
    public string CompanyEName { get; set; }
}

// 1.2 Gaming Floor
public class FloorPlanLst : RollsMary.Data.Helpers.WsMsg {

    public List<FloorPlan> data { get; set; }
    public FloorPlanLst() {
        this.Reset();
    }

    public override void Reset() {
        base.Reset();
        data = new List<FloorPlan>();
    }
}

public class FloorPlan {
    public Int64 TableRowID { get; set; }
    public int CompNo { get; set; }
    public string Type { get; set; }
    public string Name { get; set; }
    public string RoomCName { get; set; }
    public string RoomEName { get; set; }
    public string TableCName { get; set; }
    public string TableEName { get; set; }
    public int SeatID { get; set; }
    public int Left { get; set; }
    public int Top { get; set; }
    public int Rotation { get; set; }
    public int Width { get; set; }
    public int Height { get; set; }
    public string TableRemark { get; set; }
    //---- AgentInfo
    public string AgentCodeIn { get; set; }
    public string AgentCode { get; set; }
    public string AgentCName { get; set; }
    //public string AgentEName { get; set; }
    public string AccountType { get; set; }
    //public string AgentType { get; set; }
    //public string LevelType { get; set; }
    public string IsNewAccount { get; set; }
    public string IsStoreLock { get; set; }
    public string IsHighDeposit { get; set; }
    public string IsShare { get; set; }
    public string IsMonthInterest { get; set; }
    //---- CustInfo
    public string CustName { get; set; }
    public decimal WinLoss { get; set; }
    public string CurrCode { get; set; }
    public string BPlayRefNo { get; set; }
    public string PlayType { get; set; }
    public string CapitalRemark { get; set; }
    public string LeaveRemark { get; set; }
}

public class GameInfoLst : RollsMary.Data.Helpers.WsMsg {

    public List<GameInfo> data { get; set; }
    public GameInfoLst() {
        this.Reset();
    }

    public override void Reset() {
        base.Reset();
        data = new List<GameInfo>();
    }
}

public class GameInfo {
    public string AgentCodeIn { get; set; }
    public string AgentCode { get; set; }
    public string AgentCName { get; set; }
    public string AgentEName { get; set; }
    public string AccountType { get; set; }
    public string AgentType { get; set; }
    public string LevelType { get; set; }
    public string CustName { get; set; }
    public decimal WinLoss { get; set; }
    public string CurrCode { get; set; }
    public string BPlayRefNo { get; set; }
}

*/

public class SC_SetResetAgentLockRtn : WsMsg {

    public int wMsgNo { get; set; }
    public SC_SetResetAgentLockRtn() {
        this.Reset();
    }
    public override void Reset() {
        base.Reset();

    }
}

public class SyncExpenseRt {
    public long acsRowId { get; set; }

    public string dataSource { get; set; }

    public int compNo { get; set; }

    public string agentCodeIn { get; set; }

    public string customerName { get; set; }

    public DateTime debitDate { get; set; }

    public DateTime expenseDatetime { get; set; }

    public EXP_TYPE_CODE type { get; set; }

    public int unit { get; set; }

    public Decimal unitPrice { get; set; }

    public string voucherNo { get; set; }
    public string referenceNo { get; set; }

    public Decimal debitAmount { get; set; }

    public Decimal expenseAmount { get; set; }

    public string remark { get; set; }

    public EXP_CATEGORY expCategory { get; set; }

    public OPERATION operation { get; set; }

    public long? acsRefundRid { get; set; }

    public string shopName { get; set; }

    public string productDetail { get; set; }

    public EXP_CURRCODE? currCode { get; set; }

    public EXP_TYPE expType { get; set; }
}

public class SyncExpenseRtn : WsMsg {
    public long wAcsRowId { get; set; }
}

public class SC_GetAgentTelLstRt {
    public string pADAccount { get; set; }
}

public class SC_GetAgentTelLstRp : WsMsg {
    public List<AgentTelInfo> wList { get; set; }
}

public class AgentTelInfo {
    public string wAgentCodeIn { get; set; }
    public string wAgentCode_Display { get; set; }
    public string wCName { get; set; }
    public string wNickname { get; set; }
    public string wIsMDBoss { get; set; }
    public List<TelInfo> wTelList { get; set; }
}

public class TelInfo {
    public string wDialCode { get; set; }
    public string wTel { get; set; }
}

public class BTMSubmitExpenseRt {

    public string wAgentCodeIn { get; set; }
    public string wRequestAgentCodeIn { get; set; }

    public EXP_TYPE_CODE wType { get; set; }

    public string wCurrCode { get; set; }
    public Decimal wExpenseAmount { get; set; }

    public string wRemark { get; set; }
    public string wExpLocation { get; set; }
    public string wCardCodeIn { get; set; }
    public string wAgentCodeIn_Auth { get; set; }
    public string wLocation { get; set; }
}

public enum EXP_TYPE_CODE {
    LIMO,
    HOTEL,
    PLANE,
    HELICOPTER,
    PRIVATE_PLANE,
    SHOW,
    RESTAURANT,
    FERRY,
    YACHT,
    LEADING,
    PICKUP,
    TOUR_GUIDE,
    VISA,
    I,
    O,
    SHOPPING
}

public enum EXP_TYPE {
    I = 'I',
    E = 'E'
}

public enum EXP_CATEGORY {
    DINE,
    ENTERTAINMENT,
    OTHER,
    SHOPPING,
    STAY,
    TRAVEL,
}

public enum EXP_CURRCODE {
    HKD
}

public enum OPERATION {
    INSERT,
    UPDATE,
    REFUND
}


public class SC_GetCompanyLstV2Rp : WsMsg {
    [JsonProperty("result")]
    public CompanyData[] wLst { get; set; }
}

public class CompanyData {
    [JsonProperty("wCompNo")]
    public int wCompNo { get; set; }

    [JsonProperty("wName")]
    public string wName { get; set; }

    [JsonProperty("wSortSeq")]
    public int wSortSeq { get; set; }

    [JsonProperty("wMatchIP")]
    public char wMatchIP { get; set; }

    [JsonProperty("wMatchGPS")]
    public char wMatchGPS { get; set; }
}

public class SC_GetCustomerLstRp : WsMsg {
    [JsonProperty("result")]
    public CustomerData[] wLst { get; set; }
}

public class CustomerData {
    [JsonProperty("rowid")]
    public long RowID { get; set; }

    [JsonProperty("type")]
    public string wType { get; set; }

    [JsonProperty("name")]
    public string wName { get; set; }

    [JsonProperty("nickname")]
    public string wNickName { get; set; }

    [JsonProperty("identity")]
    public string wIdentity { get; set; }
}


public class SUN_GetAllowTransferLocationRt {
    [JsonProperty("agentcodein")]
    public string wAgentCodeIn { get; set; }
    [JsonProperty("currcode")]
    public string wCurrCode { get; set; }
}

public class SUN_GetAllowTransferLocationRp : WsMsg {
    [JsonProperty("result")]
    public List<RollsMary.WebAPI.SC.DataContext.ApiSCDataContext.SUN_GetAllowTransferLocationResult> wLst { get; set; }
}

public class SUN_GetTransferPreviewRp : WsMsg {
    [JsonProperty("SUN_SetTransferCentre_Preview")]
    public List<RollsMary.WebAPI.SC.DataContext.ApiSCDataContext.SUN_GetTransferPreviewResult> wLst { get; set; }
}


