using RollsMary.Others.OthersService;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Others.Service {
    public interface IOthersRepository {

        Task<GetRemittanceTranListRp> GetRemittanceTranList(GetRemittanceTranListRt pRt);

        Task<GetIOUWarnSMSRp> GetIOUWarnSMS(GetIOUWarnSMSRt pRt);

        Task<GetIOUWarnListRp> GetIOUWarnList(GetIOUWarnListRt pRt);

        Task<GetIOUWarnListRollexRp> GetIOUWarnListRollex(GetIOUWarnListRollexRt pRt);

        Task<string> SetIOUWarn(SetIOUWarnRt pRt);

        Task<string> SetSMS(SetSMSRt pRt);

        Task<OthersService.GenAccessTokenRp> GenAccessToken(string pRt);

        Task<OthersService.GetExcelExportRp> GetExcelExport(string pToken);

        Task<SetBaseRp> SetRemittanceTran(System.Collections.Generic.List<GetRemittanceTran_ByRowIDResult> pReminttanceTranData, char pActionType);

        SetRemittanceExchangeRp SetRemittanceExchange(SetRemittanceExchangeRt pRt);

        Task<GetRemittanceTran_ByRowIDRp> GetRemittanceTran_ByRowId(long RowID);

        Task<GetAgentLevelByUpLvsRp> GetAgentLevelByUpLvs(GetAgentLevelByUpLvsRt pRt);

        Task<GetRollingDailyDynamicRp> GetRollingDailyDynamic(GetRollingDailyDynamicRt pRt);

        Task<GetRollingDailyShareRp> GetRollingDailyShare(GetRollingDailyShareRt pRt);

        Task<GetCompanyRp> GetCompany(GetCompanyRt pRt);

        Task<GetCurrencyRateRp> GetCurrencyRate(string pCurrCode, string pToCurrCode, DateTime? pDate, string pYearMth, string pType, string pIsDefault, int pPageSize, int pPageNum);

        Task<OnlyMsgRp> SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt);

        Task<OnlyMsgRp> SetProcessSMSToQueProcs(SetProcessSMSToQueProcsRt pRt);

        Task<OnlyMsgRp> SetProcessSMSToQueProcsV2(SetProcessSMSToQueProcsV2Rt pRt);

        //Task<GetCustomerTelebetLogCheckExitRp> GetCustomerTelebetLogCheckExit(GetCustomerTelebetLogCheckExitRt pRt);

        //Task<GetAgentBPlayRollInfoRp> GetAgentBPlayRollInfo(GetAgentBPlayRollInfoRt pRt);

        //Task<GetTelbCapitalTranRp> GetTelbCapitalTran(GetTelbCapitalTranRt pRt);

        //Task<GetTelbIOUTranRp> GetTelbIOUTran(GetTelbIOUTranRt pRt);

        Task<GetRollingDaily_FilterListRp> GetRollingDaily_FilterList(GetRollingDaily_FilterListRt pRt);

        Task<GetJunketLstRp> GetJunketLst(GetJunketLstRt pRt);

        Task<GetJunket_ByRowIDRp> GetJunket_ByRowID(long RowID);

        Task<string> SetJunket(List<GetJunket_ByRowIDResult> pJunketData, char pActionType);

        Task<GetCustExternalRollDtlRp> GetCustExternalRollDtl(GetCustExternalRollDtlRt pRt);

        Task<GetCustExternalRollLogRp> GetCustExternalRollLog(GetCustExternalRollLogRt pRt);

        SetProcessCustExternalRollRp SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt);

        Task<GetEventRp> GetEventAsync(GetEventRt pRt);

        Task<GetEvent_ByRowIDRp> GetEvent_ByRowIDAsync(GetByRowIdRt pRt);

        Task<GetEventDtl_ByEventRidRp> GetEventDtl_ByEventRidAsync(GetByRowIdRt pRt);
        Task<GetEventGift_ByEventRidRp> GetEventGift_ByEventRidAsync(GetByRowIdRt pRt);

        GetEventRuleRp GetEventRule();
        GetGift_ByGiftTypeRp GetGift_ByGiftType(GetGift_ByGiftTypeRt pRt);

        SetProcessEventRp SetProcessEvent(SetProcessEventRt pRt);
        SetLIMOBookingRp SetLIMOBooking(SetLIMOBookingRt pRt);

        Task<GetGiftTranRp> GetGiftTran(GetGiftTranRt pRt);

        Task<GetGiftTran_ByRowIDRp> GetGiftTran_ByRowIDAsync(GetByRowIdRt pRt);

        Task<GetGiftTran_ByAgentCodeInRp> GetGiftTran_ByAgentCodeInAsync(GetGiftTran_ByAgentCodeInRt pRt);

        Task<GetGiftTranRedemptionRp> GetGiftTranRedemptionAsync(GetGiftTranRedemptionRt pRt);

        Task<GetGiftTranRedemptionLstRp> GetGiftTranRedemptionLstAsync(GetGiftTranRedemptionLstRt pRt);

        Task<GetEventGift_ByEventDtlRidRp> GetEventGift_ByEventDtlRidAsync(GetByRowIdRt pRt);

        Task<GetEvent_ByExpireDtRp> GetEvent_ByExpireDtAsync(GetEvent_ByExpireDtRt pRt);

        SetGiftTranRedemptionCentreRp SetGiftTranRedemptionCentre(SetGiftTranRedemptionCentreRt pRt);

        SetCalGiftTran_AgentRp SetCalGiftTran_Agent(SetCalGiftTran_AgentRt pRt);

        GetUsrSMSTel_ByAgentCodeInRp GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSTel_ByAgentCodeInRt pRt);

        Task<GetMDCashAgentInfoRp> GetMDCashAgentInfo(GetMDCashAgentInfoRt pRt);

        Task<GetMDCreditAgentInfoRp> GetMDCreditAgentInfo(GetMDCreditAgentInfoRt pRt);

        Task<GetMDTeamTargetInfoRp> GetMDTeamTargetInfo(GetMDTeamTargetInfoRt pRt);

        GetTargetRollingRp GetTargetRolling(GetTargetRollingRt pRt);

        SetTargetRollingRp SetTargetRolling(SetTargetRollingRt pRt);


        GetShiftUserLstRp GetShiftUserLst(GetShiftUserLstRt pRt);

        SetShiftUserLstRp SetShiftUserLst(SetShiftUserLstRt pRt);

        Task<GetOfflineOALstRp> GetOfflineOALstAsync(GetOfflineOALstRt pRt);

        Task<GetOfflineOARp> GetOfflineOAAsync(GetOfflineOARt pRt);

        Task<SetOfflineOARp> SetOfflineOAAsync(SetOfflineOARt pRt);

        GetOfflineOALstRp GetOfflineOALst(GetOfflineOALstRt pRt);

        GetOfflineOARp GetOfflineOA(GetOfflineOARt pRt);

        SetOfflineOARp SetOfflineOA(SetOfflineOARt pRt);

        GetIISOfflineBatchLstRp GetIISOfflineBatchLst();

        GetIOUTranOALstRp GetIOUTranOALst(GetIOUTranOALstRt pRt);
    }
}
