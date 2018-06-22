using RollsMary.VIP.VIPService;

namespace RollsMary.VIP.Service {
    interface IVIPRepository {
        #region VIP客戶
        SetVIPPersonRp SetVIPPerson(SetVIPPersonRt pRt);

        GetVIPPersonLstRp GetVIPPersonLst(GetVIPPersonLstRt pRt);

        GetAgentAuthLstForVIPRp GetAgentAuthLst(GetAgentAuthLstForVIPRt pRt);

        GetAgentFollowForVIPRp GetAgentFollow(GetAgentFollowForVIPRt pRt);
        #endregion

        #region VIP客戶生日
        ActionBirthdayRp ActionBirthday(ActionBirthdayRt pRt);

        GetBirthdayLstRp GetBirthdayLst(GetBirthdayLstRt pRt);

        GetBirthdayGiftLstRp GetBirthdayGiftLst(GetBirthdayGiftLstRt pRt);
        #endregion
    }
}
