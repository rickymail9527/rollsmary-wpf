using RollsMary.BPlay.BPlayService;
using System.Threading.Tasks;

namespace RollsMary.BPlay.Service {

    public interface IBPlayRepository {

        Task<GetBPlaySetRp> GetBPlaySetAsync(GetBPlaySetRt pRt);

        Task<GetBPlayTranDtlRp> GetBPlayTranDtlAsync(GetBPlayTranDtlRt pRt);

        SetBPlaySetRp SetBPlaySet(SetBPlaySetRt pRt);

        Task<GetBPlayTranAgentRp> GetBPlayTranAgentAsync(GetBPlayRt pRt);

        Task<GetCapitalTran_BPlayRp> GetCapitalTran_BPlayAsync(GetBPlayRt pRt);

        Task<GetIOUTran_BPlayRp> GetIOUTran_BPlayAsync(GetBPlayRt pRt);

        Task<GetBPlayTranSettleRp> GetBPlayTranSettleAsync(GetBPlayRt pRt);

        Task<GetBPlayTranDtlInOutRp> GetBPlayTranDtlInOutAsync(GetBPlayRt pRt);

        GetBPlayCommRp GetBPlayComm(GetBPlayCommRt pRt);
        Task<GetBPlayCommRp> GetBPlayCommAsync(GetBPlayCommRt pRt);

        Task<GetAgentBalRp> GetAgentBalAsync(GetAgentBal_BPlay pRt);

        Task<GetTransferAllTran_BPlayRp> GetTransferAllTran_BPlayAsync(GetTransferAllTran_BPlayRt pRt);

        GetTransferAllTran_BPlayRp GetTransferAllTran_BPlay(GetTransferAllTran_BPlayRt pRt);

        SetBPlayRp SetBPlay(SetBPlayRt pRt);

        SetBPlaySettleRp SetBPlaySettle(SetBPlaySettleRt pRt);

        SetBPlayExchangeRp SetBPlayExchange(SetBPlayExchangeRt pRt);

        Task<GetRptBPlayConfirmSheetRp> GetRptBPlayConfirmSheet(GetRptBPlayConfirmSheetRt pRt);

        Task<GetRollTran_BPlayRp> GetRollTran_BPlayAsync(GetBPlayRt pRt);

        GetBPlayIOURowIDRp GetBPlayIOURowID(GetBPlayIOURowIDRt pRt);
        GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt);
        SetTelebetTranDtlRp SetTelebetTranDtl(GetTelebetTranDtlResult pData, char pActionType);
        Task<string> SetBPlaySettleItemSet(SetBPlaySettleItemSetRt pRt);
        Task<GetBPlaySettleItemSetRp> GetBPlaySettleItemSet(GetBPlaySettleItemSetRt pRt);

        Task<GetChipRp> GetChip(GetChipRt pRt);
        Task<GetAgentByCodeRp> GetAgentByCode(GetAgentByCodeRt pRt);

        Task<GenAccessTokenRp> GenAccessToken(string pParam);

        Task<GetExcelExportRp> GetExcelExport(string pToken);

        Task<GetBPlayTranCommRateHistoryLstRp> GetBPlayTranCommRateHistoryLstAsync(GetBPlayTranCommRateHistoryLstRt pRt);
        Task<GetBPlayTranCommRateHistoryRp> GetBPlayTranCommRateHistoryAsync(GetBPlayTranCommRateHistoryRt pRt);
        Task<SetBPlayTranCommRateHistoryRp> SetBPlayTranCommRateHistoryAsync(SetBPlayTranCommRateHistoryRt pRt);

        CheckCanBPlayMaxRatioRp CheckCanBPlayMaxRatio(CheckCanBPlayMaxRatioRt pRt);

        GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);
        Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2Async(GetBlackListInfoByMatchKeyV2Rt pRt);
    }
}