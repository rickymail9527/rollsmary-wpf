using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication;

namespace RollsMary.WebAPI.SUN.DomainService.SpecificCommissionApplication {
    public class SpecificCommissionApplicationService : AgentApplicationService, ISpecificCommissionApplicationService {
        private ISpecificCommissionApplicationRepository _specificCommissionApplicationRepository;
        public SpecificCommissionApplicationService(ISpecificCommissionApplicationRepository pSpecificCommissionApplicationRepository, IAgentApplicationRepository pAgentApplicationRepository) : base(pAgentApplicationRepository) {
            _specificCommissionApplicationRepository = pSpecificCommissionApplicationRepository;
        }
        public GetSpecificCommissionApplicationResultRp RetrieveSpecificCommissionApplicationBy(long pRowID, long pUserID) {
            return _specificCommissionApplicationRepository.RetrieveSpecificCommissionApplicationBy(pRowID, pUserID);
        }

        public GetAgentLatestSpecificCommissionApplicationResultRp RetrieveAgentLatestSpecificCommissionApplicationBy(string pAgentCodeIn) {
            return _specificCommissionApplicationRepository.RetrieveAgentLatestSpecificCommissionApplicationBy(pAgentCodeIn);
        }

        public SetAgentApplicationRp CreateSpecificCommissionApplication(long pExecutedBy, string pAgentCodeIn, SpecificCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return CreateAgentApplication(Share.Global.Constants.AgentApplication.RecType.SPECIFICCOMM_APP, pExecutedBy, pAgentCodeIn, Share.Global.Constants.AgentApplication.SubRecType.SPECIFICCOMM_APP, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp ExamineSpecificCommissionApplication(long? rowID, long pExecutedBy, char? pRecStatus, SpecificCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return ExamineAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.SPECIFICCOMM_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp CancelSpecificCommissionApplication(long? rowID, long pExecutedBy) {
            return CancelAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.SPECIFICCOMM_APP, pExecutedBy);
        }

        public SetAgentApplicationRp ResubmitSpecificCommissionApplication(long? rowID, long pExecutedBy, SpecificCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return ResubmitAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.SPECIFICCOMM_APP, pExecutedBy, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp SetSpecificCommissionApplication(long? rowID, long pExecutedBy, char? pRecStatus, SpecificCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return SetAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.SPECIFICCOMM_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }
    }
}