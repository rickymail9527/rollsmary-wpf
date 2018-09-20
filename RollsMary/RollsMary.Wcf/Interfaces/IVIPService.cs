using RollsMary.Data.RequestModels.VIP;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.VIP;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {
    [ServiceContract]
    public interface IVIPService {
        #region VIP客戶
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionVIPPerson")]
        ActionVIPPersonRp ActionVIPPerson(ActionVIPPersonRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPPersonLst")]
        GetVIPPersonLstRp GetVIPPersonLst(GetVIPPersonLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPPersonLstByAgentCode")]
        GetVIPPersonLstByAgentCodeRp GetVIPPersonLstByAgentCode(GetVIPPersonLstByAgentCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPPersonShipLst")]
        GetVIPPersonShipLstRp GetVIPPersonShipLst(GetVIPPersonShipLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthLstForVIP")]
        GetAgentAuthLstForVIPRp GetAgentAuthLstForVIP(GetAgentAuthLstForVIPRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetVIPPersonBirthday")]
        SetVIPPersonBirthdayRp SetVIPPersonBirthday(SetVIPPersonBirthdayRt pRt);
        #endregion

        #region VIP客戶生日
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBirthday")]
        ActionBirthdayRp ActionBirthday(ActionBirthdayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBirthdayLst")]
        GetBirthdayLstRp GetBirthdayLst(GetBirthdayLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBirthdayGiftLst")]
        GetBirthdayGiftLstRp GetBirthdayGiftLst(GetBirthdayGiftLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowForVIP")]
        GetAgentFollowForVIPRp GetAgentFollowForVIP(GetAgentFollowForVIPRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBirthdayDailySummary")]
        GetBirthdayDailySummaryRp GetBirthdayDailySummary(GetBirthdayDailySummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBirthdayMonthSummary")]
        GetBirthdayMonthSummaryRp GetBirthdayMonthSummary(GetBirthdayMonthSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBirthdayDailyLst")]
        GetBirthdayDailyLstRp GetBirthdayDailyLst(GetBirthdayDailyLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBirthdayReport")]
        GetBirthdayReportRp GetBirthdayReport(GetBirthdayReportRt pRt);
        #endregion

        #region 文檔
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentForVIP")]
        GetDocumentForVIPRp GetDocumentForVIP(GetDocumentForVIPRt pRt);
        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTipsTranFilter")]
        GetTipsTranFilterRp GetTipsTranFilter(GetTipsTranFilterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgent_ByKey")]
        GetAgent_ByKeyRp GetAgent_ByKey(GetAgent_ByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsr_ByRowID")]
        GetUsr_ByRowIDRp GetUsr_ByRowID(GetUsr_ByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTipsTran")]
        SetTipsTranRp SetTipsTran(SetTipsTranRt pRt, bool pDepositMode, char InsertUpdate_Mode = 'I');

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPServiceList")]
        GetVIPServiceListRp GetVIPServiceList(GetVIPServiceListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPServiceStaffList")]
        GetVIPServiceStaffListRp GetVIPServiceStaffList(GetVIPServiceStaffListRt pRt);



        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetVIPRollTranInTouch")]
        SetVIPRollTranInTouchRp SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPRollTranInTouch")]
        GetVIPRollTranInTouchRp GetVIPRollTranInTouch(GetVIPRollTranInTouchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPRollTran")]
        GetVIPRollTranRp GetVIPRollTran(GetVIPRollTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPServiceDtl")]
        GetVIPServiceDtlRp GetVIPServiceDtl(GetVIPServiceDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPServiceDtlByLstFilter")]
        GetVIPServiceDtlByLstFilterRp GetVIPServiceDtlByLstFilter(GetVIPServiceListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPService")]
        GetVIPServiceRp GetVIPService(GetVIPServiceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNVIP_SetVIPServiceRecord")]
        SUNVIP_SetVIPServiceRecordRp SUNVIP_SetVIPServiceRecord(SUNVIP_SetVIPServiceRecordRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNVIP_SetVIPRealTimeWorkRecord")]
        SUNVIP_SetVIPRealTimeWorkRecordRp SUNVIP_SetVIPRealTimeWorkRecord(SUNVIP_SetVIPRealTimeWorkRecordRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPInTouchAgentIdentity")]
        GetVIPInTouchAgentIdentityRp GetVIPInTouchAgentIdentity(GetVIPInTouchAgentIdentityRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPServiceStaff")]
        GetVIPServiceStaffRp GetVIPServiceStaff(GetVIPServiceStaffRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranInTouchLst")]
        GetRollTranInTouchLstRp GetRollTranInTouchLst(GetRollTranInTouchLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranInTouchLst_History")]
        GetRollTranInTouchLst_HistoryRp GetRollTranInTouchLst_History(GetRollTranInTouchLst_HistoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        ResponseModels.Report.GetExcelExportRp ExcelExport(Data.RequestModels.GetExcelExportRt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPRealTimeWorkRecordList")]
        GetVIPRealTimeWorkRecordListRp GetVIPRealTimeWorkRecordList(GetVIPRealTimeWorkRecordListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPServiceAgentList")]
        GetVIPServiceAgentListRp GetVIPServiceAgentList(GetVIPServiceStaffListRt pRt);




    }
}