using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using System;
using static RollsMary.Share.Global.Constants.AgentApplication;

namespace RollsMary.WebAPI.SUN.DomainService.CreditApplication {
    public class CreditApplicationService : AgentApplicationService, ICreditApplicationService {
        private ICreditApplicationRepository _creditApplicationRepository;
        public CreditApplicationService(ICreditApplicationRepository pCreditApplicationRepository, IAgentApplicationRepository pAgentApplicationRepository) : base(pAgentApplicationRepository) {
            _creditApplicationRepository = pCreditApplicationRepository;
        }

        public GetCreditApplicationResultRp RetrieveCreditApplicationBy(long pRowID, long pUserID) {
            return _creditApplicationRepository.RetrieveCreditApplicationBy(pRowID, pUserID);
        }

        public GetCreditApplicationPreloadDataResultRp RetrieveCreditApplicationPreloadDataBy(string pAgentCodeIn, SubRecType pSubRecType, string pSubType, string pCurrCode) {
            return _creditApplicationRepository.RetrieveCreditApplicationPreloadDataBy(pAgentCodeIn, pSubRecType, pSubType, pCurrCode);
        }

        public GetAgentLatestCreditApplicationResultRp RetrieveAgentLatestCreditApplicationBy(string pAgentCodeIn, SubRecType pSubRecType) {
            return _creditApplicationRepository.RetrieveAgentLatestCreditApplicationBy(pAgentCodeIn, pSubRecType);
        }

        public SetAgentApplicationRp CreateCreditApplication(long pExecutedBy, string pAgentCodeIn, Share.Global.Constants.AgentApplication.SubRecType pSubRecType, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, CreditApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return CreateAgentApplication(Share.Global.Constants.AgentApplication.RecType.CREDIT_APP, pExecutedBy, pAgentCodeIn, pSubRecType, pAppliedReason, JsonConvert.SerializeObject(new CreditApplicationDomainRt(pCreditExpiryDate, pAppliedAmt, pCurrCode)), pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp ExamineCreditApplication(long? rowID, long pExecutedBy, char? pRecStatus, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, CreditApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return ExamineAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.CREDIT_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, JsonConvert.SerializeObject(new CreditApplicationDomainRt(pCreditExpiryDate, pAppliedAmt, pCurrCode)), pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp CancelCreditApplication(long? rowID, long pExecutedBy) {
            return CancelAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.CREDIT_APP, pExecutedBy);
        }

        public SetAgentApplicationRp ResubmitCreditApplication(long? rowID, long pExecutedBy, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, CreditApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return ResubmitAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.CREDIT_APP, pExecutedBy, pAppliedReason, JsonConvert.SerializeObject(new CreditApplicationDomainRt(pCreditExpiryDate, pAppliedAmt, pCurrCode)), pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp SetCreditApplication(long? rowID, long pExecutedBy, char? pRecStatus, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, CreditApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return SetAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.CREDIT_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, JsonConvert.SerializeObject(new CreditApplicationDomainRt(pCreditExpiryDate, pAppliedAmt, pCurrCode)), pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }
    }
}