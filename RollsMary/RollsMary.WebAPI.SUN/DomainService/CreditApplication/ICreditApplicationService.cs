using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using System;
using static RollsMary.Share.Global.Constants.AgentApplication;

namespace RollsMary.WebAPI.SUN.DomainService.CreditApplication {
    public interface ICreditApplicationService {
        GetCreditApplicationResultRp RetrieveCreditApplicationBy(long pRowID, long pUserID);

        GetCreditApplicationPreloadDataResultRp RetrieveCreditApplicationPreloadDataBy(string pAgentCodeIn, SubRecType pSubRecType, string pSubType, string pCurrCode);

        GetAgentLatestCreditApplicationResultRp RetrieveAgentLatestCreditApplicationBy(string pAgentCodeIn, SubRecType pSubRecType);

        SetAgentApplicationRp CreateCreditApplication(long pExecutedBy, string pAgentCodeIn, Share.Global.Constants.AgentApplication.SubRecType pSubRecType, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, CreditApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp ExamineCreditApplication(long? rowID, long pExecutedBy, char? pRecStatus, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, CreditApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);

        SetAgentApplicationRp CancelCreditApplication(long? rowID, long pExecutedBy);

        SetAgentApplicationRp ResubmitCreditApplication(long? rowID, long pExecutedBy, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, CreditApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp SetCreditApplication(long? rowID, long pExecutedBy, char? pRecStatus, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, CreditApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);
    }
}