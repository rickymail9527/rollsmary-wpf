using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;

namespace RollsMary.WebAPI.SUN.DomainService.ReturnedCommissionApplication {
    public class ReturnedCommissionApplicationService : AgentApplicationService, IReturnedCommissionApplicationService {
        private readonly IReturnedCommissionApplicationRepository _returnedCommissionApplicationRepository;
        private readonly IAgentApplicationRepository _agentApplicationRepository;
        public ReturnedCommissionApplicationService(IReturnedCommissionApplicationRepository pReturnedCommissionApplicationRepository, IAgentApplicationRepository pAgentApplicationRepository) : base(pAgentApplicationRepository) {
            _returnedCommissionApplicationRepository = pReturnedCommissionApplicationRepository;
            _agentApplicationRepository = pAgentApplicationRepository;
        }

        public GetReturnedCommissionApplicationResultRp RetrieveReturnedCommissionApplicationBy(long pRowID, long pUserID) {
            return _returnedCommissionApplicationRepository.RetrieveReturnedCommissionApplicationBy(pRowID, pUserID);
        }

        public GetReturnedCommissionAndPenaltyApplicationPreloadDataResultRp RetrieveReturnedCommissionApplicationPreloadDataBy(string pAgentCodeIn) {
            return _agentApplicationRepository.RetrieveReturnedCommissionAndPenaltyApplicationPreloadDataBy(pAgentCodeIn, Share.Global.Constants.CreditControlExt.RecType.SPECCOMM);
        }

        public GetAgentLatestReturnedCommissionApplicationResultRp RetrieveAgentLatestReturnedCommissionApplicationBy(string pAgentCodeIn) {
            return _returnedCommissionApplicationRepository.RetrieveAgentLatestReturnedCommissionApplicationBy(pAgentCodeIn);
        }

        public SetAgentApplicationRp CreateReturnedCommissionApplication(long pExecutedBy, string pAgentCodeIn, ReturnedCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return CreateAgentApplication(Share.Global.Constants.AgentApplication.RecType.RETURNCOMM_APP, pExecutedBy, pAgentCodeIn, Share.Global.Constants.AgentApplication.SubRecType.RETURNCOMM_APP, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp ExamineReturnedCommissionApplication(long? rowID, long pExecutedBy, char? pRecStatus, ReturnedCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return ExamineAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.RETURNCOMM_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp CancelReturnedCommissionApplication(long? rowID, long pExecutedBy) {
            return CancelAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.RETURNCOMM_APP, pExecutedBy);
        }

        public SetAgentApplicationRp ResubmitReturnedCommissionApplication(long? rowID, long pExecutedBy, ReturnedCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return ResubmitAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.RETURNCOMM_APP, pExecutedBy, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp SetReturnedCommissionApplication(long? rowID, long pExecutedBy, char? pRecStatus, ReturnedCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return SetAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.RETURNCOMM_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }
    }
}