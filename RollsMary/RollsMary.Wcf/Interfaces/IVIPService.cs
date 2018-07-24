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
        #endregion

        #region 文檔
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentForVIP")]
        GetDocumentForVIPRp GetDocumentForVIP(GetDocumentForVIPRt pRt);
        #endregion

        #region 報表
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);
        #endregion
    }
}