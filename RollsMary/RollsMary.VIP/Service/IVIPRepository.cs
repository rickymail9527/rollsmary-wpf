using RollsMary.VIP.VIPService;
using System.Threading.Tasks;

namespace RollsMary.VIP.Service {
    public interface IVIPRepository {
        Task<GetTipsTranFilterRp> GetTipsTranFilter(GetTipsTranFilterRt pRt);

        Task<GetAgent_ByKeyRp> GetAgent_ByKeyAsync(GetAgent_ByKeyRt pRt);
        Task<GetUsr_ByRowIDRp> GetUsr_ByRowIDAsync(GetUsr_ByRowIDRt pRt);

        SetTipsTranRp SetTipsTran(SetTipsTranRt pRt, bool pDepositMode = false);

        Task<GetVIPServiceListRp> GetVIPServiceListAsync(GetVIPServiceListRt pRt);

        Task<GetVIPServiceStaffListRp> GetVIPServiceStaffListAsync(GetVIPServiceStaffListRt pRt);

        Task<GetVIPRollTranInTouchRp> GetVIPRollTranInTouchAsync(GetVIPRollTranInTouchRt pRt);

        SetVIPRollTranInTouchRp SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt);

        Task<GetVIPRollTranRp> GetVIPRollTranAsync(GetVIPRollTranRt pRt);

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
        #endregion

        #region 文檔
        GetDocumentForVIPRp GetDocumentForVIP(GetDocumentForVIPRt pRt);
        #endregion

        #region 報表
        Task<GenAccessTokenRp> GenAccessToken(string pRt);

        Task<GetExcelExportRp> GetExcelExport(string pToken);
        #endregion
    }
}
