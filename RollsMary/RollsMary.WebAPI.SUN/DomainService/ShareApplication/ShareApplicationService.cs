using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiShareApplication;

namespace RollsMary.WebAPI.SUN.DomainService.ShareApplication {
    public class ShareApplicationService : AgentApplicationService, IShareApplicationService {
        private IShareApplicationRepository _shareApplicationRepository;
        public ShareApplicationService(IShareApplicationRepository pShareApplicationRepository, IAgentApplicationRepository pAgentApplicationRepository) : base(pAgentApplicationRepository) {
            _shareApplicationRepository = pShareApplicationRepository;
        }

        public GetShareApplicationResultRp RetrieveShareApplicationBy(long pRowID, long pUserID) {
            return _shareApplicationRepository.RetrieveShareApplicationBy(pRowID, pUserID);
        }

        public GetShareApplicationPreloadDataResultRp RetrieveShareApplicationPreloadDataBy(long pUserRID, string pAgentCodeIn, string pCurrCode) {
            return _shareApplicationRepository.RetrieveShareApplicationPreloadDataBy(pUserRID, pAgentCodeIn, pCurrCode);
        }

        public GetAgentLatestShareApplicationResultRp RetrieveAgentLatestShareApplicationBy(string pAgentCodeIn) {
            return _shareApplicationRepository.RetrieveAgentLatestShareApplicationBy(pAgentCodeIn);
        }

        public SetAgentApplicationRp CreateShareApplication(long pExecutedBy, string pAgentCodeIn, ShareApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return CreateAgentApplication(Share.Global.Constants.AgentApplication.RecType.SHARE_APP, pExecutedBy, pAgentCodeIn, Share.Global.Constants.AgentApplication.SubRecType.SHARE_APP, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp ExamineShareApplication(long? rowID, long pExecutedBy, char? pRecStatus, ShareApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return ExamineAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.SHARE_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp CancelShareApplication(long? rowID, long pExecutedBy) {
            return CancelAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.SHARE_APP, pExecutedBy);
        }

        public SetAgentApplicationRp ResubmitShareApplication(long? rowID, long pExecutedBy, ShareApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return ResubmitAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.SHARE_APP, pExecutedBy, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp SetShareApplication(long? rowID, long pExecutedBy, char? pRecStatus, ShareApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return SetAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.SHARE_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }
    }
}