using CRM.Data.RequestModels.Report;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Report;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IReportService" in both code and config file together.
    [ServiceContract]
    public interface IReportService {
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelAgencyList")]
        GetTravelAgencyList_ReportRp GetTravelAgencyList(GetTravelAgencyList_ReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseType")]
        GetExpenseType_ReportRp GetExpenseType(GetExpenseType_ReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRecord")]
        GetHotel_ReportRp GetHotel(GetHotel_ReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoute")]
        GetRoute_ReportRp GetRoute(GetRoute_ReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMReportLst")]
        GetCRMReportLstRp GetCRMReportLst(GetCRMReportLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFilterParamLst")]
        GetFilterParamLstRp GetFilterParamLst(GetFilterParamLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccessToken")]
        GetAccessTokenRp GetAccessToken(GetAccessTokenRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExcelReport")]
        GetExcelReportRp GetExcelReport(GetExcelReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounter")]
        GetServiceCounter_ReportRp GetServiceCounter(GetServiceCounterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventLst")]
        GetEventLstRp GetEventLst(GetEventLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompanyLst")]
        GetCompanyLstRp GetCompanyLst(GetCompanyLstRt pRt);
    }
}
