using RollsMary.Poker.PokerService;
using System.Threading.Tasks;

namespace RollsMary.Poker.Service {
    public interface IPokerRepository {

        Task<GetPokerTranLstRp> GetPokerTranLst(GetPokerTranLstRt pRt);
        Task<GetPokerInsuranceTranDtlRp> GetPokerInsuranceTranDtl(GetPokerInsuranceTranDtlRt pRt);
        Task<GenPokerInsuranceRatioLstRp> GenPokerInsuranceRatioLst(GenPokerInsuranceRatioLstRt pRt);
        Task<GetPokerInsuranceTran_ByInsTranRIDRp> GetPokerInsuranceTran_ByInsTranRID(GetPokerInsuranceTran_ByInsTranRIDRt pRt);
        Task<SetPokerInsuranceTranRp> SetPokerInsuranceTran(SetPokerInsuranceTranRt pRt);
        Task<SetPokerInsuranceRatioRp> SetPokerInsuranceRatio(SetPokerInsuranceRatioRt pRt);
        Task<GetPokerTranAgentLstRp> GetPokerTranAgentLst(GetPokerTranAgentLstRt pRt);
        Task<GetPokerInsuranceTranRp> GetPokerInsuranceTran(GetPokerInsuranceTranRt pRt);
        Task<GetPokerInsuranceRatioRp> GetPokerInsuranceRatio(GetPokerInsuranceRatioRt pRt);
        Task<GetPokerTran_ByRowIDRp> GetPokerTran_ByRowID(GetPokerTran_ByRowIDRt pRt);
        Task<GetPokerTranCentreRequestRp> GetPokerTranCentreRequest(GetPokerTranCentreRequestRt pRt);
        Task<GetPokerTranCentreRequestByRowIDRp> GetPokerTranCentreRequestByRowID(GetPokerTranCentreRequestByRowIDRt pRt);
        Task<GetPokerTranAgentLstbyFilterRp> GetPokerTranAgentLstbyFilter(GetPokerTranAgentLstbyFilterRt pRt);
        Task<SetProcessPokerSettlementRp> SetProcessPokerSettlementAsync(SetProcessPokerSettlementRt pRt);
        SetProcessPokerSettlementRp SetProcessPokerSettlement(SetProcessPokerSettlementRt pRt);
        Task<SetProcessPokerTranRp> SetProcessPokerTran(SetProcessPokerTranRt pRt);
        Task<SetPokerTranRp> SetPokerTran(SetPokerTranRt pRt);
        Task<GetPokerSettlementTranRp> GetPokerSettlementTran(GetPokerSettlementTranRt pRt);
        Task<SetProcessPokerAddCapitalRequestRp> SetProcessPokerAddCapitalRequest(SetProcessPokerAddCapitalRequestRt pRt);
        Task<GetPokerTranCentreResponse_ByRowIDRp> GetPokerTranCentreResponse_ByRowID(GetPokerTranCentreResponse_ByRowIDRt pRt);
        Task<SetPokerTranCentreApprovalRp> SetPokerTranCentreApproval(SetPokerTranCentreApprovalRt pRt);
        Task<GenPokerCommRateRp> GenPokerCommRate(GenPokerCommRateRt pRt);
        Task<SetPokerCommSetRp> SetPokerCommSet(SetPokerCommSetRt pRt);
        Task<SetPokerInsuranceTranDtlRp> SetPokerInsuranceTranDtl(SetPokerInsuranceTranDtlRt pRt);
        Task<GetPokerChipAmtAndLeaveAmtTypeRp> GetPokerChipAmtAndLeaveAmtType();
        Task<GetPokerTranAgentCapitalLstRp> GetPokerTranAgentCapitalLst(GetPokerTranAgentCapitalLstRt pRt);
        Task<SetProcessPokerTranAgentRp> SetProcessPokerTranAgent(SetProcessPokerTranAgentRt pRt);
        Task<GetTableRp> GetTableAsync(GetTableRt pRt);
        Task<GetPokerInsuranceTranDtl_byInsRIDRp> GetPokerInsuranceTranDtl_byInsRIDAsync(GetPokerInsuranceTranDtl_byInsRIDRt pRt);
        Task<SetBaseRp> SetProcessPokerInsuranceTranDtl(SetProcessPokerInsuranceTranDtlRt pRt);
        Task<GetPokerReserveLstRp> GetPokerReserveLst(GetPokerReserveLstRt pRt);
        Task<SetPokerReserveRp> SetPokerReserve(SetPokerReserveRt pRt);

        Task<GetPokerAgentRollLstRp> GetGetPokerAgentRollLst(GetPokerAgentRollLstRt pRt);
        Task<GetPokerAgentRollDtl_ByRowIDRp> GetPokerAgentRollDtl_ByRowID(GetPokerAgentRollDtl_ByRowIDRt pRt);
        Task<SetProcessPokerAgentRollRp> SetProcessPokerAgentRoll(SetProcessPokerAgentRollRt pRt);

        GetPokerCompanyLstRp GetPokerCompanyLst();
    }
}
