using RollsMary.Data.RequestModels.VIP;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.VIP;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {
    [ServiceContract]
    public interface IVIPService {
        #region VIP客戶
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetVIPPerson")]
        SetVIPPersonRp SetVIPPerson(SetVIPPersonRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPPersonLst")]
        GetVIPPersonLstRp GetVIPPersonLst(GetVIPPersonLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthLstForVIP")]
        GetAgentAuthLstForVIPRp GetAgentAuthLstForVIP(GetAgentAuthLstForVIPRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowForVIP")]
        GetAgentFollowForVIPRp GetAgentFollowForVIP(GetAgentFollowForVIPRt pRt);
        #endregion

        #region VIP客戶生日
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBirthday")]
        ActionBirthdayRp ActionBirthday(ActionBirthdayRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBirthdayLst")]
        GetBirthdayLstRp GetBirthdayLst(GetBirthdayLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBirthdayGiftLst")]
        GetBirthdayGiftLstRp GetBirthdayGiftLst(GetBirthdayGiftLstRt pRt);
        #endregion
    }
}