using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;

namespace RollsMary.WebAPI.SUN.DomainService.PenaltyApplication {
    public class PenaltyApplicationService : AgentApplicationService, IPenaltyApplicationService {
        private readonly IPenaltyApplicationRepository _penaltyApplicationRepository;
        private readonly IAgentApplicationRepository _agentApplicationRepository;
        public PenaltyApplicationService(IPenaltyApplicationRepository pPenaltyApplicationRepository, IAgentApplicationRepository pAgentApplicationRepository) : base(pAgentApplicationRepository) {
            _penaltyApplicationRepository = pPenaltyApplicationRepository;
            _agentApplicationRepository = pAgentApplicationRepository;
        }

        public GetPenaltyApplicationResultRp RetrievePenaltyApplicationBy(long pRowID, long pUserID) {
            return _penaltyApplicationRepository.RetrievePenaltyApplicationBy(pRowID, pUserID);
        }

        public GetReturnedCommissionAndPenaltyApplicationPreloadDataResultRp RetrievePenaltyApplicationPreloadDataBy(string pAgentCodeIn) {
            return _agentApplicationRepository.RetrieveReturnedCommissionAndPenaltyApplicationPreloadDataBy(pAgentCodeIn, Share.Global.Constants.CreditControlExt.RecType.PENALTY);
        }

        public GetAgentLatestPenaltyApplicationResultRp RetrieveAgentLatestPenaltyApplicationBy(string pAgentCodeIn) {
            return _penaltyApplicationRepository.RetrieveAgentLatestPenaltyApplicationBy(pAgentCodeIn);
        }

        public SetAgentApplicationRp CreatePenaltyApplication(long pExecutedBy, string pAgentCodeIn, PenaltyApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return CreateAgentApplication(Share.Global.Constants.AgentApplication.RecType.PENALTY_APP, pExecutedBy, pAgentCodeIn, Share.Global.Constants.AgentApplication.SubRecType.PENALTY_APP, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp ExaminePenaltyApplication(long? rowID, long pExecutedBy, char? pRecStatus, PenaltyApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return ExamineAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.PENALTY_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp CancelPenaltyApplication(long? rowID, long pExecutedBy) {
            return CancelAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.PENALTY_APP, pExecutedBy);
        }

        public SetAgentApplicationRp ResubmitPenaltyApplication(long? rowID, long pExecutedBy, PenaltyApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return ResubmitAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.PENALTY_APP, pExecutedBy, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp SetPenaltyApplication(long? rowID, long pExecutedBy, char? pRecStatus, PenaltyApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return SetAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.PENALTY_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }
    }
}