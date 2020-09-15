using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.CreditApplication {
    public interface ICreditApplicationService {
        List<GetCreditApplicationTotalItemRp> RetrieveCreditApplicationTotalByStatus(long pUserID, string pCreditType, CreditApplicationStatus? pRecStatusKey, string pKeywords);
        Tuple<int, List<GetCreditApplicationListItemRp>> RetrieveCreditApplicationListByStatus(long pUserID, string pCreditType, List<CreditApplicationStatus> pRecStatusKeys, string pKeywords, int pPage, int pPageSize);
        GetCreditApplicationResultRp RetrieveCreditApplicationBy(long pRowID, long pUserID);
        SetCreditApplicationRp CreateCreditApplication(long executedBy, string pAgentCodeIn, string pCreditType, DateTime? pEffectiveDate, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, string pAppliedReason);
        SetCreditApplicationRp ExamineCreditApplication(long? rowID, long executedBy, char? pRecStatus, decimal? pAppliedAmt, string pExaminedReason);
        SetCreditApplicationRp CancelCreditApplication(long? rowID, long executedBy);
        SetCreditApplicationRp ResubmitCreditApplication(long? rowID, long executedBy, decimal? pAppliedAmt, string pAppliedReason);
        SetCreditApplicationRp SetCreditApplication(long? rowID, long executedBy, char? pRecStatus, string pCreditType, DateTime? pEffectiveDate, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, string pAppliedReason, string pExaminedReason);
    }
}