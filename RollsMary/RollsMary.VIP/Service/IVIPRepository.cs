using RollsMary.VIP.VIPService;
using System.Threading.Tasks;

namespace RollsMary.VIP.Service {
    public interface IVIPRepository {
        Task<GetTipsTranFilterRp> GetTipsTranFilter(GetTipsTranFilterRt pRt);

        Task<GetAgent_ByKeyRp> GetAgent_ByKeyAsync(GetAgent_ByKeyRt pRt);
        Task<GetUsr_ByRowIDRp> GetUsr_ByRowIDAsync(GetUsr_ByRowIDRt pRt);

        SetTipsTranRp SetTipsTran(SetTipsTranRt pRt, bool pDepositMode = false, char InsertUpdate_Mode = 'I');

        Task<GetVIPServiceListRp> GetVIPServiceListAsync(GetVIPServiceListRt pRt);

        Task<GetVIPServiceStaffListRp> GetVIPServiceStaffListAsync(GetVIPServiceStaffListRt pRt);

        Task<GetVIPServiceAgentListRp> GetVIPServiceAgentListAsync(GetVIPServiceStaffListRt pRt);

        Task<GetVIPRollTranInTouchRp> GetVIPRollTranInTouchAsync(GetVIPRollTranInTouchRt pRt);

        SetVIPRollTranInTouchRp SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt);

        Task<GetVIPRollTranRp> GetVIPRollTranAsync(GetVIPRollTranRt pRt);

        Task<GetVIPServiceDtlRp> GetVIPServiceDtlAsync(GetVIPServiceDtlRt pRt);

        Task<GetVIPServiceDtlByLstFilterRp> GetVIPServiceDtlByLstFilterAsync(GetVIPServiceListRt pRt);

        Task<GetVIPServiceRp> GetVIPServiceAsync(GetVIPServiceRt pRt);

        Task<SUNVIP_SetVIPServiceRecordRp> SUNVIP_SetVIPServiceRecordAsync(SUNVIP_SetVIPServiceRecordRt pRt);
        Task<SUNVIP_SetVIPRealTimeWorkRecordRp> SUNVIP_SetVIPRealTimeWorkRecordAsync(SUNVIP_SetVIPRealTimeWorkRecordRt pRt);

        Task<GetVIPInTouchAgentIdentityRp> GetVIPInTouchAgentIdentityAsync(GetVIPInTouchAgentIdentityRt pRt);

        Task<GetVIPServiceStaffRp> GetVIPServiceStaffAsync(GetVIPServiceStaffRt pRt);

        Task<GetRollTranInTouchLstRp> GetRollTranInTouchLstAsync(GetRollTranInTouchLstRt pRt);

        Task<GetRollTranInTouchLst_HistoryRp> GetRollTranInTouchLst_HistoryAsync(GetRollTranInTouchLst_HistoryRt pRt);

        #region VIP客戶
        ActionVIPPersonRp ActionVIPPerson(ActionVIPPersonRt pRt);

        GetVIPPersonLstRp GetVIPPersonLst(GetVIPPersonLstRt pRt);

        GetVIPPersonLstByAgentCodeRp GetVIPPersonLstByAgentCode(GetVIPPersonLstByAgentCodeRt pRt);

        GetVIPPersonShipLstRp GetVIPPersonShipLst(GetVIPPersonShipLstRt pRt);

        GetAgentAuthLstForVIPRp GetAgentAuthLst(GetAgentAuthLstForVIPRt pRt);

        SetVIPPersonBirthdayRp SetVIPPersonBirthday(SetVIPPersonBirthdayRt pRt);
        #endregion

        #region VIP客戶生日
        ActionBirthdayRp ActionBirthday(ActionBirthdayRt pRt);

        GetBirthdayLstRp GetBirthdayLst(GetBirthdayLstRt pRt);

        GetBirthdayGiftLstRp GetBirthdayGiftLst(GetBirthdayGiftLstRt pRt);

        GetAgentFollowForVIPRp GetAgentFollow(GetAgentFollowForVIPRt pRt);

        GetBirthdayDailySummaryRp GetBirthdayDailySummary(GetBirthdayDailySummaryRt pRt);

        GetBirthdayMonthSummaryRp GetBirthdayMonthSummary(GetBirthdayMonthSummaryRt pRt);

        GetBirthdayDailyLstRp GetBirthdayDailyLst(GetBirthdayDailyLstRt pRt);

        GetBirthdayReportRp GetBirthdayReport(GetBirthdayReportRt pRt);
        #endregion

        #region 文檔
        GetDocumentForVIPRp GetDocumentForVIP(GetDocumentForVIPRt pRt);
        #endregion

        #region 報表
        Task<GenAccessTokenRp> GenAccessToken(string pRt);

        Task<GetExcelExportRp> GetExcelExport(string pToken);
        #endregion
        Task<GetVIPRealTimeWorkRecordListRp> GetVIPRealTimeWorkRecordListAsync(GetVIPRealTimeWorkRecordListRt pRt);

    }
}
