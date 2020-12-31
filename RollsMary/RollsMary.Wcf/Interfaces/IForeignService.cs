using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Foreign;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels;
using RollsMary.Wcf.ResponseModels.Foreign;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface IForeignService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTourLst")]
        GetForeignTourLstRp GetForeignTourLst(GetForeignTourLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTourByRowId")]
        GetForeignTourByRowIdRp GetForeignTourByRowId(GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTourDtlByRID")]
        GetForeignTourDtlByRIDRp GetForeignTourDtlByRID(GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTourDtlByTourRID")]
        GetForeignTourDtlByTourRIDRp GetForeignTourDtlByTourRID(GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignGameSiteList")]
        GetForeignGameSiteListRp GetForeignGameSiteList();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetForeignTour")]
        GetForeignTourByRowIdRp SetForeignTour(SetForeignTourRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetForeignTourDtl")]
        SetBaseRp SetForeignTourDtl(SetForeignTourDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignGameSiteLst")]
        GetForeignGameSiteLstRp GetForeignGameSiteLst(GetForeignGameSiteLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignGameSite_ByRowID")]
        GetForeignGameSite_ByRowIDRp GetForeignGameSite_ByRowID(GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignGameSiteDtl_ByGameSiteRowID")]
        GetForeignGameSiteDtl_ByGameSiteRowIDRp GetForeignGameSiteDtl_ByGameSiteRowID(GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignGameSiteDtl_ByRowID")]
        GetForeignGameSiteDtl_ByRowIDRp GetForeignGameSiteDtl_ByRowID(GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetForeignGameSite")]
        SetBaseRp SetForeignGameSite(SetForeignGameSiteRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetForeignGameSiteDtl")]
        SetBaseRp SetForeignGameSiteDtl(SetForeignGameSiteDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTranDtl")]
        GetForeignTranDtlRp GetForeignTranDtl(GetForeignTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTranAgent")]
        GetForeignTranAgentRp GetForeignTranAgent(GetForeignRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTranDtlInOut")]
        GetForeignTranDtlInOutRp GetForeignTranDtlInOut(GetForeignRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignSiteCommDrink")]
        GetForeignSiteCommDrinkRp GetForeignSiteCommDrink(GetForeignSiteCommDrinkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTranSettle")]
        GetForeignTranSettleRp GetForeignTranSettle(GetForeignRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTourByTourNo")]
        GetForeignTourByTourNoRp GetForeignTourByTourNo(GetForeignRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetForeign")]
        SetForeignRp SetForeign(SetForeignRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetForeignSettle")]
        SetForeignSettleRp SetForeignSettle(SetForeignSettleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTranDtlRoll")]
        GetForeignTranDtlRollRp GetForeignTranDtlRoll(GetForeignTranDtlRollRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetForeignV2")]
        SetForeignV2Rp SetForeignV2(SetForeignV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTranDtl_ByRowID")]
        GetForeignTranDtl_ByRowIDRp GetForeignTranDtl_ByRowID(GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetForeignSettleV2")]
        SetForeignSettleV2Rp SetForeignSettleV2(SetForeignSettleV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTranDtlV2")]
        GetForeignTranDtlV2Rp GetForeignTranDtlV2(GetForeignTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTranDtl_ByRefNo")]
        GetForeignTranDtl_ByRefNoRp GetForeignTranDtl_ByRefNo(GetForeignTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetForeignTranSettleV2")]
        GetForeignTranSettleV2Rp GetForeignTranSettleV2(GetForeignRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRollTranSMSStatusForeign")]
        SetRollTranSMSStatusForeignRp SetRollTranSMSStatusForeign(SetRollTranSMSStatusForeignRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOU_Foreign")]
        GetIOU_ForeignRp GetIOU_Foreign(GetIOU_ForeignRt pRt);

    }
}