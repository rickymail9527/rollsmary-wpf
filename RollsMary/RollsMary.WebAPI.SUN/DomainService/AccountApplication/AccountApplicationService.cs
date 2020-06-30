using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;

namespace RollsMary.WebAPI.SUN.DomainService.AccountApplication {
    public class AccountApplicationService : AgentApplicationService, IAccountApplicationService {
        private IAccountApplicationRepository _accountApplicationRepository;
        public AccountApplicationService(IAccountApplicationRepository pAccountApplicationRepository, IAgentApplicationRepository pAgentApplicationRepository) : base(pAgentApplicationRepository) {
            _accountApplicationRepository = pAccountApplicationRepository;
        }
        public GetAccountApplicationResultRp RetrieveAccountApplicationBy(long pRowID, long pUserID) {
            return _accountApplicationRepository.RetrieveAccountApplicationBy(pRowID, pUserID);
        }

        public GetAgentLatestAccountApplicationResultRp RetrieveAgentLatestAccountApplicationBy(string pAgentCodeIn) {
            return _accountApplicationRepository.RetrieveAgentLatestAccountApplicationBy(pAgentCodeIn);
        }

        public SetAgentApplicationRp CreateAccountApplication(long pExecutedBy, string pAgentCodeIn, AccountApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return CreateAgentApplication(Share.Global.Constants.AgentApplication.RecType.ACCOUNT_APP, pExecutedBy, pAgentCodeIn, Share.Global.Constants.AgentApplication.SubRecType.ACCOUNT_APP, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp ExamineAccountApplication(long? rowID, long pExecutedBy, char? pRecStatus, AccountApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return ExamineAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.ACCOUNT_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp CancelAccountApplication(long? rowID, long pExecutedBy) {
            return CancelAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.ACCOUNT_APP, pExecutedBy);
        }

        public SetAgentApplicationRp ResubmitAccountApplication(long? rowID, long pExecutedBy, AccountApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return ResubmitAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.ACCOUNT_APP, pExecutedBy, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp SetAccountApplication(long? rowID, long pExecutedBy, char? pRecStatus, AccountApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return SetAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.ACCOUNT_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }
    }
}