using RollsMary.Data.RequestModels.VIP;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.VIP;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IPlaceService" in both code and config file together.
    [ServiceContract]
    public interface IVIPService {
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
        SetTipsTranRp SetTipsTran(SetTipsTranRt pRt, bool pDepositMode);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPService")]
        SUNVIP_SetVIPServiceRecordRp SUNVIP_SetVIPServiceRecord(SUNVIP_SetVIPServiceRecordRt pRt);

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



    }
}