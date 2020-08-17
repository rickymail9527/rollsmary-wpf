using System;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    public class CreditApplicationDomainRt {
        public DateTime? CreditExpiryDate { get; private set; }
        public decimal? AppliedAmt { get; private set; }
        public string CurrCode { get; private set; }
        public CreditApplicationDomainRt(DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode) {
            CreditExpiryDate = pCreditExpiryDate;
            AppliedAmt = pAppliedAmt;
            CurrCode = pCurrCode;
        }
    }
}