using RollsMary.Data.RequestModels.Report;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Report;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface IReportService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActiveRpt")]
        GetActiveRptRp ActiveRpt(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetParamList")]
        GetParamListRp GetParamList(GetParamListRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetReportList")]
        GetReportListRp GetReportList(GetReportListRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetReportGrpList")]
        GetReportGrpListRp GetReportGrpList(GetReportListRt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetReportAccountingOptLst")]
        GetReportAccountingOptLstRp GetReportAccountingOptLst(Data.RequestModels.OnlyBaseRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/OPDB_GetReportOperateCompOptLst_REPORT")]
        OPDB_GetReportOperateCompOptLst_REPORTRp OPDB_GetReportOperateCompOptLst_REPORT();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompNameList_ByCompNoList")]
        GetCompNameList_ByCompNoListRp GetCompNameList_ByCompNoList(GetCompNameList_ByCompNoListRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMemberList_Marketing")]
        GetTeamMemberList_MarketingRp GetTeamMemberList_Marketing(GetTeamMemberList_MarketingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamListByUsrId")]
        GetTeamListByUsrIdRp GetTeamListByUsrId(GetTeamListByUsrIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRptGiftTicketLst")]
        GetRptGiftTicketLstRp GetRptGiftTicketLst(Data.RequestModels.OnlyBaseRt rt);
    }
}