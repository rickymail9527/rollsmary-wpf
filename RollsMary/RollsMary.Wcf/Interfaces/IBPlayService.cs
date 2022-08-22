using RollsMary.Data.RequestModels.BPlay;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.BPlay;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IBPlayService" in both code and config file together.
    [ServiceContract]
    public interface IBPlayService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlaySet")]
        GetBPlaySetRp GetBPlaySet(GetBPlaySetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBPlaySet")]
        SetBPlaySetRp SetBPlaySet(SetBPlaySetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranDtl")]
        GetBPlayTranDtlRp GetBPlayTranDtl(GetBPlayTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranAgent")]
        GetBPlayTranAgentRp GetBPlayTranAgent(GetBPlayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_BPlay")]
        GetCapitalTran_BPlayRp GetCapitalTran_BPlay(GetBPlayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_BPlay")]
        GetIOUTran_BPlayRp GetIOUTran_BPlay(GetBPlayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranSettle")]
        GetBPlayTranSettleRp GetBPlayTranSettle(GetBPlayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranDtlInOut")]
        GetBPlayTranDtlInOutRp GetBPlayTranDtlInOut(GetBPlayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayComm")]
        GetBPlayCommRp GetBPlayComm(GetBPlayCommRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentBal")]
        GetAgentBalRp GetAgentBal(GetAgentBal_BPlay pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentBal")]
        SetBPlayRp SetBPlay(SetBPlayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBPlaySettle")]
        SetBPlaySettleRp SetBPlaySettle(SetBPlaySettleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBPlayExchange")]
        SetBPlayExchangeRp SetBPlayExchange(SetBPlayExchangeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRptBPlayConfirmSheet")]
        GetRptBPlayConfirmSheetRp GetRptBPlayConfirmSheet(GetRptBPlayConfirmSheetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTran_BPlay")]
        GetRollTran_BPlayRp GetRollTran_BPlay(GetBPlayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTransferAllTran_BPlay")]
        GetTransferAllTran_BPlayRp GetTransferAllTran_BPlay(GetTransferAllTran_BPlayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayIOURowID")]
        GetBPlayIOURowIDRp GetBPlayIOURowID(GetBPlayIOURowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranDtl")]
        GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetTranDtl")]
        SetTelebetTranDtlRp SetTelebetTranDtl(SetTelebetTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlaySettleItemSet")]
        GetBPlaySettleItemSetRp GetBPlaySettleItemSet(GetBPlaySettleItemSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBPlaySettleItemSet")]
        string SetBPlaySettleItemSet(SetBPlaySettleItemSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChip")]
        GetChipRp GetChip(GetChipRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByCode")]
        GetAgentByCodeRp GetAgentByCode(GetAgentByCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        RollsMary.Wcf.ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        RollsMary.Wcf.ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranCommRateHistory")]
        GetBPlayTranCommRateHistoryRp GetBPlayTranCommRateHistory(GetBPlayTranCommRateHistoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranCommRateHistoryLst")]
        GetBPlayTranCommRateHistoryLstRp GetBPlayTranCommRateHistoryLst(GetBPlayTranCommRateHistoryLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBPlayTranCommRateHistory")]
        SetBPlayTranCommRateHistoryRp SetBPlayTranCommRateHistory(SetBPlayTranCommRateHistoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckCanBPlayMaxRatio")]
        CheckCanBPlayMaxRatioRp CheckCanBPlayMaxRatio(CheckCanBPlayMaxRatioRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackListInfoByMatchKeyV2")]
        GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);
    }
}