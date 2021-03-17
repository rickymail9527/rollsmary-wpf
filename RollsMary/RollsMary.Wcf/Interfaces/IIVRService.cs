using RollsMary.Data.RequestModels.IVR;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.IVR;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IService1" in both code and config file together.
    [ServiceContract]
    public interface IIVRService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAPIClickToDial")]
        SetCiscoAPIRp SetAPIClickToDial(SetAPIClickToDialRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAPIRedial")]
        SetCiscoAPIRp SetAPIRedial(SetAPIRedialRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAPIOtp")]
        SetCiscoAPIRp SetAPIOtp(SetAPIOtpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAPIPinVerify")]
        SetCiscoAPIRp SetAPIPinVerify(SetAPIPinVerifyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAPIPinReset")]
        SetCiscoAPIRp SetAPIPinReset(SetAPIPinResetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPasswordByToken")]
        GetPasswordByTokenRp GetPasswordByToken(GetPasswordByTokenRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPasswordByToken_Queue")]
        GetPasswordByToken_QueueRp GetPasswordByToken_Queue(GetPasswordByToken_QueueRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetQueueMessageByToken")]
        GetQueueMessageByTokenRp GetQueueMessageByToken(GetQueueMessageByTokenRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/Setdb_ivr1_buffer")]
        Setdb_ivr1_bufferRp Setdb_ivr1_buffer(Setdb_ivr1_bufferRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/Setdb_ivr_queue")]
        Setdb_ivr_queueRp Setdb_ivr_queue(Setdb_ivr_queueRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAppsLatestStatus")]
        GetAppsLatestStatusRp GetAppsLatestStatus(GetAppsLatestStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetApiAuthDone")]
        SetApiAuthDoneRp SetApiAuthDone(SetApiAuthDoneRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/PostAgentPasswordAction")]
        PostAgentPasswordActionRp PostAgentPasswordAction(PostAgentPasswordActionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIVRActionVerifyRequestDtl")]
        GetIVRActionVerifyRequestDtlRp GetIVRActionVerifyRequestDtl(GetIVRActionVerifyRequestDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessIVRActionVerifyRequest")]
        SetProcessIVRActionVerifyRequestRp SetProcessIVRActionVerifyRequest(SetProcessIVRActionVerifyRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIVRActionVerifyRequestByRowID")]
        GetIVRActionVerifyRequestByRowIDRp GetIVRActionVerifyRequestByRowID(GetByRowIdRt_IVR pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetIVRActionVerifyRequest")]
        SetIVRActionVerifyRequestRp SetIVRActionVerifyRequest(SetIVRActionVerifyRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetApiLookUp")]
        GetApiLookUpRp GetApiLookUp(GetApiLookUpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_ByTel")]
        GetUsrSMSTel_ByTelRp GetUsrSMSTel_ByTel(GetUsrSMSTel_ByTelRt pRt);
    }
}