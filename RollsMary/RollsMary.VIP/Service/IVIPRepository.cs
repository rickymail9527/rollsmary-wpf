using RollsMary.VIP.VIPService;

namespace RollsMary.VIP.Service {
    interface IVIPRepository {
        #region VIP客戶
        ActionVIPPersonRp ActionVIPPerson(ActionVIPPersonRt pRt);

        GetVIPPersonLstRp GetVIPPersonLst(GetVIPPersonLstRt pRt);

        GetVIPPersonAgentByVIPPersonRidRp GetVIPPersonAgentByVIPPersonRid(GetVIPPersonAgentByVIPPersonRidRt pRt);

        GetAgentAuthLstForVIPRp GetAgentAuthLst(GetAgentAuthLstForVIPRt pRt);
        #endregion

        #region VIP客戶生日
        ActionBirthdayRp ActionBirthday(ActionBirthdayRt pRt);

        GetBirthdayLstRp GetBirthdayLst(GetBirthdayLstRt pRt);

        GetBirthdayGiftLstRp GetBirthdayGiftLst(GetBirthdayGiftLstRt pRt);

        GetAgentFollowForVIPRp GetAgentFollow(GetAgentFollowForVIPRt pRt);
        #endregion

        #region 文檔
        GetDocumentForVIPRp GetDocumentForVIP(GetDocumentForVIPRt pRt);
        #endregion
    }
}
