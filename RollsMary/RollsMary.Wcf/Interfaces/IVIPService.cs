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
        [WebInvoke(Method = "POST", UriTemplate = "/ActionVIPPerson")]
        ActionVIPPersonRp ActionVIPPerson(ActionVIPPersonRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPPersonLst")]
        GetVIPPersonLstRp GetVIPPersonLst(GetVIPPersonLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPPersonAgentByVIPPersonRid")]
        GetVIPPersonAgentByVIPPersonRidRp GetVIPPersonAgentByVIPPersonRid(GetVIPPersonAgentByVIPPersonRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthLstForVIP")]
        GetAgentAuthLstForVIPRp GetAgentAuthLstForVIP(GetAgentAuthLstForVIPRt pRt);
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

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowForVIP")]
        GetAgentFollowForVIPRp GetAgentFollowForVIP(GetAgentFollowForVIPRt pRt);
        #endregion

        #region 文檔
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentForVIP")]
        GetDocumentForVIPRp GetDocumentForVIP(GetDocumentForVIPRt pRt);
        #endregion
    }
}