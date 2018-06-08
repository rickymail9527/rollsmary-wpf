using RollsMary.Data.RequestModels.Others;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Others;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface IOthersService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUWarnSMS")]
        GetIOUWarnSMSRp GetIOUWarnSMS(GetIOUWarnSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUWarnList")]
        GetIOUWarnListRp GetIOUWarnList(GetIOUWarnListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUWarnListRollex")]
        GetIOUWarnListRollexRp GetIOUWarnListRollex(GetIOUWarnListRollexRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetIOUWarn")]
        string SetIOUWarn(SetIOUWarnRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSMS")]
        string SetSMS(SetSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRemittanceTranList")]
        GetRemittanceTranListRp GetRemittanceTranList(GetRemittanceTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel")]
        GetUsrSMSTelRp GetUsrSMSTel(GetUsrSMSTelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRemittanceTran")]
        ResponseModels.SetBaseRp SetRemittanceTran(SetRemittanceTranRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRemittanceExchange")]
        SetRemittanceExchangeRp SetRemittanceExchange(SetRemittanceExchangeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRemittance_ByRowID")]
        GetRemittanceTran_ByRowIDRp GetRemittanceTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLevelByUpLvs")]
        GetAgentLevelByUpLvsRp GetAgentLevelByUpLvs(GetAgentLevelByUpLvsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingDailyDynamic")]
        GetRollingDailyDynamicRp GetRollingDailyDynamic(GetRollingDailyDynamicRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingDailyShare")]
        GetRollingDailyShareRp GetRollingDailyShare(GetRollingDailyShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompany")]
        ResponseModels.Master.GetCompanyRp GetCompany(RollsMary.Data.RequestModels.Master.GetCompanyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCurrencyRate")]
        GetCurrencyRateRp GetCurrencyRate(GetCurrencyRateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessSMS")]
        ResponseModels.OnlyMsgRp SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessSMSToQueProcs")]
        ResponseModels.OnlyMsgRp SetProcessSMSToQueProcs(SetProcessSMSToQueProcsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessSMSToQueProcsV2")]
        ResponseModels.OnlyMsgRp SetProcessSMSToQueProcsV2(SetProcessSMSToQueProcsV2Rt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetCustomerTelebetLogCheckExit")]
        //GetCustomerTelebetLogCheckExitRp GetCustomerTelebetLogCheckExit(GetCustomerTelebetLogCheckExitRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentBPlayRollInfo")]
        //GetAgentBPlayRollInfoRp GetAgentBPlayRollInfo(GetAgentBPlayRollInfoRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetTelbCapitalTran")]
        //GetTelbCapitalTranRp GetTelbCapitalTran(GetTelbCapitalTranRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetTelbIOUTran")]
        //GetTelbIOUTranRp GetTelbIOUTran(GetTelbIOUTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingDaily_FilterList")]
        GetRollingDaily_FilterListRp GetRollingDaily_FilterList(GetRollingDaily_FilterListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetJunketLst")]
        GetJunketLstRp GetJunketLst(GetJunketLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetJunket_ByRowID")]
        GetJunket_ByRowIDRp GetJunket_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetJunket")]
        string SetJunket(SetJunketRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustExternalRollDtl")]
        GetCustExternalRollDtlRp GetCustExternalRollDtl(GetCustExternalRollDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustExternalRollLog")]
        GetCustExternalRollLogRp GetCustExternalRollLog(GetCustExternalRollLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessCustExternalRoll")]
        SetProcessCustExternalRollRp SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEvent")]
        GetEventRp GetEvent(GetEventRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEvent_ByRowID")]
        GetEvent_ByRowIDRp GetEvent_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventDtl_ByEventRid")]
        GetEventDtl_ByEventRidRp GetEventDtl_ByEventRid(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventGift_ByEventRid")]
        GetEventGift_ByEventRidRp GetEventGift_ByEventRid(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventRule")]
        GetEventRuleRp GetEventRule();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGift_ByGiftType")]
        GetGift_ByGiftTypeRp GetGift_ByGiftType(GetGift_ByGiftTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessEvent")]
        SetProcessEventRp SetProcessEvent(SetProcessEventRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetLIMOBooking")]
        SetLIMOBookingRp SetLIMOBooking(SetLIMOBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGiftTran")]
        GetGiftTranRp GetGiftTran(GetGiftTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGiftTran_ByRowID")]
        GetGiftTran_ByRowIDRp GetGiftTran_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGiftTran_ByAgentCodeIn")]
        GetGiftTran_ByAgentCodeInRp GetGiftTran_ByAgentCodeIn(GetGiftTran_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGiftTranRedemption")]
        GetGiftTranRedemptionRp GetGiftTranRedemption(GetGiftTranRedemptionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGiftTranRedemptionLst")]
        GetGiftTranRedemptionLstRp GetGiftTranRedemptionLst(GetGiftTranRedemptionLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventGift_ByEventDtlRid")]
        GetEventGift_ByEventDtlRidRp GetEventGift_ByEventDtlRid(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEvent_ByExpireDt")]
        GetEvent_ByExpireDtRp GetEvent_ByExpireDt(GetEvent_ByExpireDtRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGiftTranRedemptionCentre")]
        SetGiftTranRedemptionCentreRp SetGiftTranRedemptionCentre(SetGiftTranRedemptionCentreRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCalGiftTran_Agent")]
        SetCalGiftTran_AgentRp SetCalGiftTran_Agent(SetCalGiftTran_AgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_ByAgentCodeIn")]
        GetUsrSMSTel_ByAgentCodeInRp GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSTel_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDCreditAgentInfo")]
        GetMDCreditAgentInfoRp GetMDCreditAgentInfo(GetMDCreditAgentInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDCashAgentInfo")]
        GetMDCashAgentInfoRp GetMDCashAgentInfo(GetMDCashAgentInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDTeamTargetInfo")]
        GetMDTeamTargetInfoRp GetMDTeamTargetInfo(GetMDTeamTargetInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTargetRolling")]
        GetTargetRollingRp GetTargetRolling(GetTargetRollingRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTargetRolling")]
        SetTargetRollingRp SetTargetRolling(SetTargetRollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftUserLst")]
        GetShiftUserLstRp GetShiftUserLst(GetShiftUserLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShiftUserLst")]
        SetShiftUserLstRp SetShiftUserLst(SetShiftUserLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOfflineOALst")]
        GetOfflineOALstRp GetOfflineOALst(GetOfflineOALstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOfflineOA")]
        GetOfflineOARp GetOfflineOA(GetOfflineOARt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOfflineOA")]
        SetOfflineOARp SetOfflineOA(SetOfflineOARt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIISOfflineBatchLst")]
        GetIISOfflineBatchLstRp GetIISOfflineBatchLst();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTranOALst")]
        GetIOUTranOALstRp GetIOUTranOALst(GetIOUTranOALstRt pRt);
    }
}