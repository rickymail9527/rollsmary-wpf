using RollsMary.Poker.PokerService;
using System.Threading.Tasks;

namespace RollsMary.Poker.Service {
    public interface IPokerRepository {

        Task<GetPokerTranLstRp> GetPokerTranLstAsync(GetPokerTranLstRt pRt);
        //Task<GetPokerInsuranceTranDtlRp> GetPokerInsuranceTranDtlAsync(GetPokerInsuranceTranDtlRt pRt);
        //Task<GenPokerInsuranceRatioLstRp> GenPokerInsuranceRatioLstAsync(GenPokerInsuranceRatioLstRt pRt);
        //Task<GetPokerInsuranceTran_ByInsTranRIDRp> GetPokerInsuranceTran_ByInsTranRIDAsync(GetPokerInsuranceTran_ByInsTranRIDRt pRt);
        //Task<SetPokerInsuranceTranRp> SetPokerInsuranceTranAsync(SetPokerInsuranceTranRt pRt);
        //Task<SetPokerInsuranceRatioRp> SetPokerInsuranceRatioAsync(SetPokerInsuranceRatioRt pRt);
        Task<GetPokerTranAgentLstRp> GetPokerTranAgentLstAsync(GetPokerTranAgentLstRt pRt);
        //Task<GetPokerInsuranceTranRp> GetPokerInsuranceTranAsync(GetPokerInsuranceTranRt pRt);
        //Task<GetPokerInsuranceRatioRp> GetPokerInsuranceRatioAsync(GetPokerInsuranceRatioRt pRt);
        Task<GetPokerTran_ByRowIDRp> GetPokerTran_ByRowIDAsync(GetPokerTran_ByRowIDRt pRt);
        Task<GetPokerTranCentreRequestRp> GetPokerTranCentreRequestAsync(GetPokerTranCentreRequestRt pRt);
        Task<GetPokerTranCentreRequestByRowIDRp> GetPokerTranCentreRequestByRowIDAsync(GetPokerTranCentreRequestByRowIDRt pRt);
        Task<GetPokerTranAgentLstbyFilterRp> GetPokerTranAgentLstbyFilterAsync(GetPokerTranAgentLstbyFilterRt pRt);
        Task<SetProcessPokerSettlementRp> SetProcessPokerSettlementAsync(SetProcessPokerSettlementRt pRt);
        SetProcessPokerSettlementRp SetProcessPokerSettlement(SetProcessPokerSettlementRt pRt);
        Task<SetProcessPokerTranRp> SetProcessPokerTranAsync(SetProcessPokerTranRt pRt);
        Task<SetPokerTranRp> SetPokerTranAsync(SetPokerTranRt pRt);
        Task<GetPokerSettlementTranRp> GetPokerSettlementTranAsync(GetPokerSettlementTranRt pRt);
        Task<SetProcessPokerAddCapitalRequestRp> SetProcessPokerAddCapitalRequestAsync(SetProcessPokerAddCapitalRequestRt pRt);
        Task<GetPokerTranCentreResponse_ByRowIDRp> GetPokerTranCentreResponse_ByRowIDAsync(GetPokerTranCentreResponse_ByRowIDRt pRt);
        Task<SetPokerTranCentreApprovalRp> SetPokerTranCentreApprovalAsync(SetPokerTranCentreApprovalRt pRt);
        Task<GenPokerCommRateRp> GenPokerCommRateAsync(GenPokerCommRateRt pRt);
        GenPokerCommRateRp GenPokerCommRate(GenPokerCommRateRt pRt);
        Task<SetPokerCommSetRp> SetPokerCommSetAsync(SetPokerCommSetRt pRt);
        //Task<SetPokerInsuranceTranDtlRp> SetPokerInsuranceTranDtlAsync(SetPokerInsuranceTranDtlRt pRt);
        Task<GetPokerChipAmtAndLeaveAmtTypeRp> GetPokerChipAmtAndLeaveAmtTypeAsync();
        Task<GetPokerTranAgentCapitalLstRp> GetPokerTranAgentCapitalLstAsync(GetPokerTranAgentCapitalLstRt pRt);
        GetPokerTranAgentCapitalLstRp GetPokerTranAgentCapitalLst(GetPokerTranAgentCapitalLstRt pRt);
        Task<SetProcessPokerTranAgentRp> SetProcessPokerTranAgentAsync(SetProcessPokerTranAgentRt pRt);
        SetProcessPokerTranAgentRp SetProcessPokerTranAgent(SetProcessPokerTranAgentRt pRt);
        Task<GetTableRp> GetTableAsync(GetTableRt pRt);
        //Task<GetPokerInsuranceTranDtl_byInsRIDRp> GetPokerInsuranceTranDtl_byInsRIDAsync(GetPokerInsuranceTranDtl_byInsRIDRt pRt);
        //Task<SetBaseRp> SetProcessPokerInsuranceTranDtlAsync(SetProcessPokerInsuranceTranDtlRt pRt);
        Task<GetPokerReserveLstRp> GetPokerReserveLstAsync(GetPokerReserveLstRt pRt);
        Task<SetPokerReserveRp> SetPokerReserveAsync(SetPokerReserveRt pRt);
        Task<GetPokerAgentRollLstRp> GetPokerAgentRollLstAsync(GetPokerAgentRollLstRt pRt);
        GetPokerAgentRollLstRp GetPokerAgentRollLst(GetPokerAgentRollLstRt pRt);
        Task<GetPokerAgentRollDtl_ByRowIDRp> GetPokerAgentRollDtl_ByRowIDAsync(GetPokerAgentRollDtl_ByRowIDRt pRt);
        Task<SetProcessPokerAgentRollRp> SetProcessPokerAgentRollAsync(SetProcessPokerAgentRollRt pRt);
        GetPokerCompanyLstRp GetPokerCompanyLst();
        Task<GetPokerCommRateByAgentCodeInRp> GetPokerCommRateByAgentCodeInAsync(GetPokerCommRateByAgentCodeInRt pRt);
        GetPokerCommRateByAgentCodeInRp GetPokerCommRateByAgentCodeIn(GetPokerCommRateByAgentCodeInRt pRt);
        Task<GetPokerAgentRollSMSPreviewRp> GetPokerAgentRollSMSPreviewAsync(GetPokerAgentRollSMSPreviewRt pRt);
        Task<GetPokerAgentRollSendSMSResultRp> GetPokerAgentRollSendSMSResultAsync(GetPokerAgentRollSendSMSResultRt pRt);
        Task<SetPokerAgentRollRp> SetPokerAgentRollAsync(SetPokerAgentRollRt pRt);
        Task<GetPokerSettleItemSetRp> GetPokerSettleItemSetAsync(GetPokerSettleItemSetRt pRt);
        Task<SetPokerSettleItemSetRp> SetPokerSettleItemSetAsync(SetPokerSettleItemSetRt pRt);
        Task<GetAgentByCodeRp> GetAgentByCodeAsync(GetAgentByCodeRt pRt);
        Task<OnlyMsgRp> SetPokerSettleItemSet_Special(SetPokerSettleItemSet_SpecialRt pRt);
        GetPokerAgentRollDtl_ByAgentCodeInRp GetPokerAgentRollDtl_ByAgentCodeIn(GetPokerAgentRollDtl_ByAgentCodeInRt pRt);
        Task<GetPokerAgentRollManagementLstRp> GetPokerAgentRollManagementLstAsync(GetPokerAgentRollManagementLstRt pRt);
        Task<GetPokerLevelRp> GetPokerLevelAsync(GetPokerLevelRt pRt);
        Task<GetPokerNewsRp> GetPokerNewsAsync(GetPokerNewsRt pRt);
        Task<GetPokerNewsByRowIDRp> GetPokerNewsByRowIDAsync(GetPokerNewsByRowIDRt pRt);
        Task<GetPokerNewsContentRp> GetPokerNewsContentAsync(GetPokerNewsContentRt pRt);
        Task<GetPokerNewsContentByRowIDRp> GetPokerNewsContentByRowIDAsync(GetPokerNewsContentByRowIDRt pRt);
        Task<GetPokerNewsGroupRp> GetPokerNewsGroupAsync(GetPokerNewsGroupRt pRt);
        GetPokerNewsGroupRp GetPokerNewsGroup(GetPokerNewsGroupRt pRt);
        Task<SetProcessPokerNewsRp> SetProcessPokerNewsAsync(SetProcessPokerNewsRt pRt);
    }
}
