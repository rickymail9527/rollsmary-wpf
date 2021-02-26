using RollsMary.Base.IVRService;
using System.Threading.Tasks;

namespace RollsMary.Base.Service {

    public interface IIVRRepository {

        SetCiscoAPIRp SetAPIClickToDial(SetAPIClickToDialRt pRt);

        SetCiscoAPIRp SetAPIRedial(SetAPIRedialRt pRt);

        SetCiscoAPIRp SetAPIOtp(SetAPIOtpRt pRt);

        SetCiscoAPIRp SetAPIPinVerify(SetAPIPinVerifyRt pRt);

        SetCiscoAPIRp SetAPIPinReset(SetAPIPinResetRt pRt);

        GetPasswordByTokenRp GetPasswordByToken(GetPasswordByTokenRt pGetPasswordByTokenRt);

        Setdb_ivr1_bufferRp Setdb_ivr1_buffer(Setdb_ivr1_bufferRt pSetdb_ivr1_bufferRt);

        GetPasswordByToken_QueueRp GetPasswordByToken_Queue(GetPasswordByToken_QueueRt pGetPasswordByToken_QueueRt);

        Task<GetQueueMessageByTokenRp> GetQueueMessageByTokenAsync(GetQueueMessageByTokenRt pGetQueueMessageByTokenRt);

        Setdb_ivr_queueRp Setdb_ivr_queue(Setdb_ivr_queueRt pSetdb_ivr_queueRt);

        GetAppsLatestStatusRp GetAppsLatestStatus(GetAppsLatestStatusRt pGetAppsLatestStatusRt);

        Task<SetApiAuthDoneRp> SetApiAuthDoneAsync(SetApiAuthDoneRt pRt);

        PostAgentPasswordActionRp PostAgentPasswordAction(PostAgentPasswordActionRt pPostAgentPasswordActionRt);

        Task<GetIVRActionVerifyRequestDtlRp> GetIVRActionVerifyRequestDtlAsync(GetIVRActionVerifyRequestDtlRt pRt);

        Task<SetProcessIVRActionVerifyRequestRp> SetProcessIVRActionVerifyRequestAsync(SetProcessIVRActionVerifyRequestRt pRt);

        Task<GetIVRActionVerifyRequestByRowIDRp> GetIVRActionVerifyRequestByRowIDAsync(GetByRowIdRt_IVR pRt);

        Task<SetIVRActionVerifyRequestRp> SetIVRActionVerifyRequestAsync(SetIVRActionVerifyRequestRt pRt);

        Task<GetApiLookUpRp> GetApiLookUp(GetApiLookUpRt pRt);

        GetUsrSMSTel_ByTelRp GetUsrSMSTel_ByTel(GetUsrSMSTel_ByTelRt pRt);

    }
}