using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.CreditApplication {
    public class CreditApplicationService : ICreditApplicationService {
        private ICreditApplicationRepository _creditApplicationRepository;
        public CreditApplicationService(ICreditApplicationRepository pCreditApplicationRepository, IAutoMapper pAutoMapper) {
            _creditApplicationRepository = pCreditApplicationRepository;
        }
        public List<GetCreditApplicationTotalItemRp> RetrieveCreditApplicationTotalByStatus(long pUserID, string pCreditType, CreditApplicationStatus? pRecStatusKey, string pKeywords) {
            var result = _creditApplicationRepository.RetrieveCreditApplicationTotalByStatus(pUserID, pCreditType, pRecStatusKey == null ? null : ((char)pRecStatusKey).ToString(), pKeywords);

            result.Item2.AddRange(Share.Global.Constants.CreditApplication.VALID_STATUS_LIST
                .Where(status => !result.Item2.Any(r => r.Key == status) && (!result.Item1 || status != CreditApplicationStatus.REVIEWING))
                .Select(status => new GetCreditApplicationTotalItemRp() { RecStatus = (char)status }));
            return result.Item2;
        }

        public Tuple<int, List<GetCreditApplicationListItemRp>> RetrieveCreditApplicationListByStatus(long pUserID, string pCreditType, List<CreditApplicationStatus> pRecStatusKeys, string pKeywords, int pPage, int pPageSize) {
            return _creditApplicationRepository.RetrieveCreditApplicationListByStatus(pUserID, pCreditType, pRecStatusKeys == null ? null : $"|{string.Join("|", pRecStatusKeys.Distinct().Select(key => (char)key))}|", pKeywords, pPage, pPageSize);
        }

        public GetCreditApplicationResultRp RetrieveCreditApplicationBy(long pRowID, long pUserID) {
            return _creditApplicationRepository.RetrieveCreditApplicationBy(pRowID, pUserID);
        }

        public SetCreditApplicationRp CreateCreditApplication(long executedBy, string pAgentCodeIn, string pCreditType, DateTime? pEffectiveDate, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, string pAppliedReason) {
            return _creditApplicationRepository.SetCreditApplication(null, executedBy, pAgentCodeIn, (char)CreditApplicationStatus.REVIEWING, pCreditType, pEffectiveDate, pCreditExpiryDate, pAppliedAmt, pCurrCode, pAppliedReason, null, 'I', false, ConstantString.MOBILE_MAIN_COMPNO);
        }

        public SetCreditApplicationRp ExamineCreditApplication(long? rowID, long executedBy, char? pRecStatus, decimal? pAppliedAmt, string pExaminedReason) {
            return _creditApplicationRepository.SetCreditApplication(rowID, executedBy, null, pRecStatus, null, null, null, pAppliedAmt, null, null, pExaminedReason, 'U', true, ConstantString.MOBILE_MAIN_COMPNO);
        }

        public SetCreditApplicationRp CancelCreditApplication(long? rowID, long executedBy) {
            return _creditApplicationRepository.SetCreditApplication(rowID, executedBy, null, null, null, null, null, null, null, null, null, 'C', false, ConstantString.MOBILE_MAIN_COMPNO);
        }

        public SetCreditApplicationRp ResubmitCreditApplication(long? rowID, long executedBy, decimal? pAppliedAmt, string pAppliedReason) {
            return _creditApplicationRepository.SetCreditApplication(rowID, executedBy, null, (char)CreditApplicationStatus.REVIEWING, null, null, null, pAppliedAmt, null, pAppliedReason, null, 'U', false, ConstantString.MOBILE_MAIN_COMPNO);
        }

        public SetCreditApplicationRp SetCreditApplication(long? rowID, long executedBy, char? pRecStatus, string pCreditType, DateTime? pEffectiveDate, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, string pAppliedReason, string pExaminedReason)
        {
            return _creditApplicationRepository.SetCreditApplication(rowID, executedBy, null, pRecStatus, pCreditType, pEffectiveDate, pCreditExpiryDate, pAppliedAmt, pCurrCode, pAppliedReason, pExaminedReason, 'U', false, ConstantString.MOBILE_MAIN_COMPNO);
        }
    }
}