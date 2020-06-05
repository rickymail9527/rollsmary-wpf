using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.CreditApplication
{
    public interface ICreditApplicationRepository
    {
        Tuple<bool, List<GetCreditApplicationTotalItemRp>> RetrieveCreditApplicationTotalByStatus(long pUserID, string pCreditType, string pRecStatusKeys, string pKeywords);

        Tuple<int, List<GetCreditApplicationListItemRp>> RetrieveCreditApplicationListByStatus(long pUserID, string pCreditType, string pRecStatusKeys, string pKeywords, int pPage, int pPageSize);

        GetCreditApplicationResultRp RetrieveCreditApplicationBy(long pRowID, long pUserID);

        SetCreditApplicationRp SetCreditApplication(long? rowID, long executedBy, string pAgentCodeIn, char? pRecStatus, string pCreditType, DateTime? pEffectiveDate, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, string pAppliedReason, string pExaminedReason, char pActionType, bool pIsExamined, int pMainCompNo);
    }
}