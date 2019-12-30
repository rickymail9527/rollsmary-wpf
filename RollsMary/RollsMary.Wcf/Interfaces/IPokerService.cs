using RollsMary.Data.RequestModels.Poker;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Poker;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IPlaceService_NotePad" in both code and config file together.
    [ServiceContract]
    public interface IPokerService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranLst")]
        GetPokerTranLstRp GetPokerTranLst(GetPokerTranLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranAgentLst")]
        GetPokerTranAgentLstRp GetPokerTranAgentLst(GetPokerTranAgentLstRt pRt);


        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetPokerInsuranceTranDtl")]
        //GetPokerInsuranceTranDtlRp GetPokerInsuranceTranDtl(GetPokerInsuranceTranDtlRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GenPokerInsuranceRatioLst")]
        //GenPokerInsuranceRatioLstRp GenPokerInsuranceRatioLst(GenPokerInsuranceRatioLstRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetPokerInsuranceTran_ByInsTranRID")]
        //GetPokerInsuranceTran_ByInsTranRIDRp GetPokerInsuranceTran_ByInsTranRID(GetPokerInsuranceTran_ByInsTranRIDRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetPokerInsuranceTran")]
        //SetPokerInsuranceTranRp SetPokerInsuranceTran(SetPokerInsuranceTranRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetPokerInsuranceRatio")]
        //SetPokerInsuranceRatioRp SetPokerInsuranceRatio(SetPokerInsuranceRatioRt pRt);



        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranAgentLstbyFilter")]
        GetPokerTranAgentLstbyFilterRp GetPokerTranAgentLstbyFilter(GetPokerTranAgentLstbyFilterRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetPokerInsuranceRatio")]
        //GetPokerInsuranceRatioRp GetPokerInsuranceRatio(GetPokerInsuranceRatioRt pRt);



        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetPokerInsuranceTran")]
        //GetPokerInsuranceTranRp GetPokerInsuranceTran(GetPokerInsuranceTranRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTran_ByRowID")]
        GetPokerTran_ByRowIDRp GetPokerTran_ByRowID(GetPokerTran_ByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranCentreRequest")]
        GetPokerTranCentreRequestRp GetPokerTranCentreRequest(GetPokerTranCentreRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranCentreRequestByRowID")]
        GetPokerTranCentreRequestByRowIDRp GetPokerTranCentreRequestByRowID(GetPokerTranCentreRequestByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessPokerSettlement")]
        SetProcessPokerSettlementRp SetProcessPokerSettlement(SetProcessPokerSettlementRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessPokerTran")]
        SetProcessPokerTranRp SetProcessPokerTran(SetProcessPokerTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPokerTran")]
        SetPokerTranRp SetPokerTran(SetPokerTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranCentreResponse_ByRowID")]
        GetPokerTranCentreResponse_ByRowIDRp GetPokerTranCentreResponse_ByRowID(GetPokerTranCentreResponse_ByRowIDRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerSettlementTran")]
        GetPokerSettlementTranRp GetPokerSettlementTran(GetPokerSettlementTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPokerTranCentreApproval")]
        SetPokerTranCentreApprovalRp SetPokerTranCentreApproval(SetPokerTranCentreApprovalRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessPokerAddCapitalRequest")]
        SetProcessPokerAddCapitalRequestRp SetProcessPokerAddCapitalRequest(SetProcessPokerAddCapitalRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenPokerCommRate")]
        GenPokerCommRateRp GenPokerCommRate(GenPokerCommRateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPokerCommSet")]
        SetPokerCommSetRp SetPokerCommSet(SetPokerCommSetRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetPokerInsuranceTranDtl")]
        //SetPokerInsuranceTranDtlRp SetPokerInsuranceTranDtl(SetPokerInsuranceTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerChipAmtAndLeaveAmtType")]
        GetPokerChipAmtAndLeaveAmtTypeRp GetPokerChipAmtAndLeaveAmtType();


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranAgentCapitalLst")]
        GetPokerTranAgentCapitalLstRp GetPokerTranAgentCapitalLst(GetPokerTranAgentCapitalLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessPokerTranAgent")]
        SetProcessPokerTranAgentRp SetProcessPokerTranAgent(SetProcessPokerTranAgentRt pRt);


        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetPokerInsuranceTranDtl_byInsRID")]
        //GetPokerInsuranceTranDtl_byInsRIDRp GetPokerInsuranceTranDtl_byInsRID(GetPokerInsuranceTranDtl_byInsRIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTable")]
        GetTableRp GetTable(GetTableRt pRt);


        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetProcessPokerInsuranceTranDtl")]
        //SetBaseRp SetProcessPokerInsuranceTranDtl(SetProcessPokerInsuranceTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerAgentRollLst")]
        GetPokerAgentRollLstRp GetPokerAgentRollLst(GetPokerAgentRollLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerReserveLst")]
        GetPokerReserveLstRp GetPokerReserveLst(GetPokerReserveLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPokerReserveWithPokerNickName")]
        SetPokerReserveWithPokerNickNameRp SetPokerReserveWithPokerNickName(SetPokerReserveWithPokerNickNameRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerAgentRollDtl_ByRowID")]
        GetPokerAgentRollDtl_ByRowIDRp GetPokerAgentRollDtl_ByRowID(GetPokerAgentRollDtl_ByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessPokerAgentRoll")]
        SetProcessPokerAgentRollRp SetProcessPokerAgentRoll(SetProcessPokerAgentRollRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerCompanyLst")]
        GetPokerCompanyLstRp GetPokerCompanyLst();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerCommRateByAgentCodeIn")]
        GetPokerCommRateByAgentCodeInRp GetPokerCommRateByAgentCodeIn(GetPokerCommRateByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerAgentRollSMSPreview")]
        GetPokerAgentRollSMSPreviewRp GetPokerAgentRollSMSPreview(GetPokerAgentRollSMSPreviewRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerAgentRollSendSMSResult")]
        GetPokerAgentRollSendSMSResultRp GetPokerAgentRollSendSMSResult(GetPokerAgentRollSendSMSResultRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPokerAgentRoll")]
        SetPokerAgentRollRp SetPokerAgentRoll(SetPokerAgentRollRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerSettleItemSet")]
        GetPokerSettleItemSetRp GetPokerSettleItemSet(GetPokerSettleItemSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPokerSettleItemSet")]
        SetPokerSettleItemSetRp SetPokerSettleItemSet(SetPokerSettleItemSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByCode")]
        GetAgentByCodeRp GetAgentByCode(GetAgentByCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPokerSettleItemSet_Special")]
        ResponseModels.OnlyMsgRp SetPokerSettleItemSet_Special(SetPokerSettleItemSet_SpecialRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerAgentRollDtl_ByAgentCodeIn")]
        GetPokerAgentRollDtl_ByAgentCodeInRp GetPokerAgentRollDtl_ByAgentCodeIn(GetPokerAgentRollDtl_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerAgentRollManagementLst")]
        GetPokerAgentRollManagementLstRp GetPokerAgentRollManagementLst(GetPokerAgentRollManagementLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerLevel")]
        GetPokerLevelRp GetPokerLevel(GetPokerLevelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerNews")]
        GetPokerNewsRp GetPokerNews(GetPokerNewsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerNewsByRowID")]
        GetPokerNewsByRowIDRp GetPokerNewsByRowID(GetPokerNewsByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerNewsContent")]
        GetPokerNewsContentRp GetPokerNewsContent(GetPokerNewsContentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerNewsContentByRowID")]
        GetPokerNewsContentByRowIDRp GetPokerNewsContentByRowID(GetPokerNewsContentByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerNewsGroup")]
        GetPokerNewsGroupRp GetPokerNewsGroup(GetPokerNewsGroupRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessPokerNews")]
        SetProcessPokerNewsRp SetProcessPokerNews(SetProcessPokerNewsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerAgent")]
        GetPokerAgentRp GetPokerAgent(GetPokerAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPokerAgent")]
        SetPokerAgentRp SetPokerAgent(SetPokerAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranLstWithProvisional")]
        GetPokerTranLstWithProvisionalRp GetPokerTranLstWithProvisional(GetPokerTranLstWithProvisionalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerBetLimitSetByRowID")]
        GetPokerBetLimitSetByRowIDRp GetPokerBetLimitSetByRowID(GetPokerBetLimitSetByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranAgentLstWithProvisionalbyFilter")]
        GetPokerTranAgentLstWithProvisionalbyFilterRp GetPokerTranAgentLstWithProvisionalbyFilter(GetPokerTranAgentLstWithProvisionalbyFilterRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPokerProvisionalAgent")]
        SetPokerProvisionalAgentRp SetPokerProvisionalAgent(SetPokerProvisionalAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranAgentLstForPlaceV2")]
        GetPokerTranAgentLstForPlaceV2Rp GetPokerTranAgentLstForPlaceV2(GetPokerTranAgentLstForPlaceV2Rt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerCardCode")]
        GetPokerCardCodeRp GetPokerCardCode(GetPokerCardCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPitTranCustList_Poker")]
        GetPitTranCustList_PokerRp GetPitTranCustList_Poker(GetPitTranCustList_PokerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPokerRollingCentreResponse")]
        SetPokerRollingCentreResponseRp SetPokerRollingCentreResponse(SetPokerRollingCentreResponseRt pRt);
    }
}
