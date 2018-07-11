using RollsMary.VIP.VIPService;

namespace RollsMary.VIP.Service {
    interface IVIPRepository {
        #region VIP客戶
        ActionVIPPersonRp ActionVIPPerson(ActionVIPPersonRt pRt);

        GetVIPPersonLstRp GetVIPPersonLst(GetVIPPersonLstRt pRt);

        GetVIPPersonLstByAgentCodeRp GetVIPPersonLstByAgentCode(GetVIPPersonLstByAgentCodeRt pRt);

        GetVIPPersonShipLstRp GetVIPPersonShipLst(GetVIPPersonShipLstRt pRt);

        GetAgentAuthLstForVIPRp GetAgentAuthLst(GetAgentAuthLstForVIPRt pRt);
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
    }
}
