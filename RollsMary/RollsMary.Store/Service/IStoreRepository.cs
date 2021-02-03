using RollsMary.Store.StoreService;
using System.Threading.Tasks;

namespace RollsMary.Store.Service {
    public interface IStoreRepository {

        Task<GetChipTranRp> GetChipTranAsync(GetChipTranRt pGetChipTranRt);

        Task<GetAgentChipsByCageRp> GetAgentChipsByCageAsync(GetAgentChipsByCageRt pGetAgentChipsByCageRt);

        Task<GetIOUOutstandingByAgentRp> GetIOUOutstandingByAgentAsync(GetIOUOutstandingByAgentRt pGetIOUOutstandingByAgentRt);

        Task<GetIOUOutstandingByAgent_IOUStoreRp> GetIOUOutstandingByAgent_IOUStoreAsync(GetIOUOutstandingByAgentRt pGetIOUOutstandingByAgentRt);

        Task<GetChipIIOURefNo_ByAgentRp> GetChipIIOURefNo_ByAgentAsync(GetChipIIOURefNo_ByAgentRt pGetChipIIOURefNo_ByAgentRt);

        Task<GetChipIIOURefNo_ByAgentAllRp> GetChipIIOURefNo_ByAgentAllAsync(GetChipIIOURefNo_ByAgentRt pGetChipIIOURefNo_ByAgentRt);

        Task<GetCapitalTran_StoreRp> GetCapitalTran_StoreAsync(GetCapitalTran_StoreRt pGetCapitalTran_StoreRt);

        Task<GetIOU_OSListRp> GetIOU_OSListAsync(GetIOU_OSListRt pGetIOU_OSListRt);

        Task<GetAgentByCodeInRp> GetAgentByCodeIn(GetAgentByCodeInRt pRt);

        //Task<GetCapitalTran_Store_RowIDRp> GetCapitalTran_Store_RowIDAsync(long RowID);
        Task<GetCapitalTran_Store_RefNoRp> GetCapitalTran_Store_RefNoAsync(GetCapitalTran_Store_RefNoRt pRt);

        Task<GetMonthlyInterestWorkListRp> GetMonthlyInterestWorkList(GetMonthlyInterestWorkListRt pRt);

        Task<GetMonthlyInterestWorkPartialPointListRp> GetMonthlyInterestWorkPartialPointList(GetMonthlyInterestWorkPartialPointListRt pRt);

        Task<SetProcessMonthlyInterestRp> SetProcessMonthlyInterest(SetProcessMonthlyInterestRt pRt);

        Task<GetChipTranWithSameRefNoRp> GetChipTranWithSameRefNo(GetChipTranWithSameRefNoRt pRt);

        Task<GetChipTran_RowIDRp> GetChipTran_RowIDAsync(long RowID);

        Task<GetChipTran_RefNoRp> GetChipTran_RefNoAsync(GetChipTran_RefNoRt pRt);

        Task<GetAgentAuthByCodeInRp> GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt);

        Task<GetIOUTran_ByRowID_StoreRp> GetIOUTran_ByRowID_Store(GetIOUTran_ByRowID_StoreRt pRt);

        Task<GetChipTran_BySearchRp> GetChipTran_BySearch(GetChipTran_BySearchRt pRt);

        Task<GetCapitalTranWithSameRefNoRp> GetCapitalTranWithSameRefNo(string pRefNo, long pRowId);

        Task<GetCapitalTran_ByAgent_HoldRp> GetCapitalTran_ByAgent_HoldAsync(GetCapitalTranRt pRt);

        Task<GetCapitalTran_ByAgent_MthRp> GetCapitalTran_ByAgent_MthAsync(GetCapitalTranRt pRt);

        Task<GetCapitalTran_ByAgent_StoreRp> GetCapitalTran_ByAgent_StoreAsync(GetCapitalTranRt pRt);

        Task<GetIOUAllowFreeze_ByAgentRp> GetIOUAllowFreeze_ByAgentAsync(GetCapitalTranRt pRt);

        Task<GetCapitalTran_ByAgent_FreezeRp> GetCapitalTran_ByAgent_FreezeAsync(GetCapitalTranRt pRt);

        Task<GetCapitalTran_ByAgent_GroupMRp> GetCapitalTran_ByAgent_GroupMAsync(GetCapitalTranRt pRt);

        Task<GenAccessTokenRp> GenAccessToken(string pRt);
        Task<GetExcelExportRp> GetExcelExport(string pToken);

        Task<GetIOUTran_RptAustRp> GetIOUTran_RptAust(GetIOUTran_RptAustRt pRt);
        Task<GetPrintData_IOUTranRp> GetPrintData_IOUTran(GetPrintData_IOUTranRt pRt);

        Task<GetAgentHoldAmount_ByCurrCodeRp> GetAgentHoldAmount_ByCurrCodeAsync(GetAgentChipsByCageRt pRt);

        Task<GetCreditTranCapitalAmtRp> GetCreditTranCapitalAmtAsync(GetCreditTranCapitalAmtRt pRt);

        Task<SetChipTranDtlTelebetRp> SetChipTranDtlTelebetAsync(SetChipTranDtlTelebetRt pRt);

        Task<GetChipTranMapping_ByAgentRp> GetChipTranMapping_ByAgentAsync(GetChipTranMapping_ByAgentRt pRt);

        Task<GetChipTranMapping_ByChipTranRIDRp> GetChipTranMapping_ByChipTranRIDAsync(GetChipTranMapping_ByChipTranRIDRt pRt);

        Task<GetRollTranForGroupMarkerInfoRp> GetRollTranForGroupMarkerInfoAsync(GetRollTranForGroupMarkerInfoRt pRt);

        Task<GetGroupMarkerInfo_ByAgentRp> GetGroupMarkerInfo_ByAgentAsync(GetGroupMarkerInfo_ByAgentRt pRt);

        Task<GetWinLossDtlForGroupMarkerInfoRp> GetWinLossDtlForGroupMarkerInfoAsync(GetWinLossDtlForGroupMarkerInfoRt pRt);

        Task<SetPropsChipTranRp> SetPropsChipTran(GetPropsChipTran_StoreResult pData, char pActionType);
        Task<GetTelebetTranDtlRp> GetTelebetTranDtl(GetTelebetTranDtlRt pRt);
        Task<SetTelebetTranDtlRp> SetTelebetTranDtl(GetTelebetTranDtlResult pData, string pFunctionCD, string pIsEasyBetFlow, char pActionType);

        string SetBatchMonthlyInterest(SetProcessMonthlyInterestRt pRt);

        Task<SetChipTranMappingRp> SetChipTranMapping(SetChipTranMappingRt pRt);
        Task<GetTelebetAgentWalletTranByRowIDRp> GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt);
        Task<SetProcessTelebetAgentWalletTranRp> SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt);

        Task<SetBaseRp> CheckAgentIsCreateQualified(CheckAgentIsCreateQualifiedRt pRt);
        Task<GetBPlayTranDtl_StoreRp> GetBPlayTranDtl_StoreAsync(GetBPlayTranDtl_StoreRt pRt);
        Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);

        GetAgentDailyCashOutRp GetAgentDailyCashOut(GetAgentDailyCashOutRt pRt);

        //Task<GetUsrSMSTel_CountTelRp> GetUsrSMSTel_CountTelAsync(GetUsrSMSTel_CountTelRt pRt);
        #region "SUNERP"

        Task<SendOpTeleBetMonitoringSMSRp> SendOpTeleBetMonitoringSMSAsync(SendOpTeleBetMonitoringSMSRt pRt);

        Task<SetTelebetPropsChipTranByRowIdRp> SetTelebetPropsChipTranByRowIdAsync(long telebetPropsChipRowId, string inputGuid, long pUpdBy);

        Task<GetTelebetPropsChipTranListByRowIDRp> GetTelebetPropsChipTranListByRowID(GetTelebetPropsChipTranListByRowIDRt pRt);

        Task<GetAgentOverdueMarkerSummaryByAgentCodeInRp> GetAgentOverdueMarkerSummaryByAgentCodeInAsync(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt);

        Task<GetAgentProfileHoldChipTranListRp> GetAgentProfileHoldChipTranListAsync(GetAgentProfileHoldChipTranListRt pRt);

        Task<GetProgramCentreAgentRp> GetProgramCentreAgentAsync(GetProgramCentreAgentRt pRt);

        Task<SendSunERPSMSResultRp> SendSunERPSMSResultAsync(SendSunERPSMSResultRt pRt);

        Task<GetRollingApplication_ByAgentCodeInRp> GetRollingApplication_ByAgentCodeInAsync(GetRollingApplication_ByAgentCodeInRt pRt);

        Task<GetRollingApplicationAgent_ByAPPRIDRp> GetRollingApplicationAgent_ByAPPRIDAsync(GetRollingApplicationAgent_ByAPPRIDRt pRt);
        #endregion "SUNERP"
    }
}
