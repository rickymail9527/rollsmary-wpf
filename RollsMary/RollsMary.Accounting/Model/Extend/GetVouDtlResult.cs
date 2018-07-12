using System;

namespace RollsMary.Accounting.AccountingService {
    public partial class GetVouDtlResult {
        //private string _DisplayCurrCode;
        //public string DisplayCurrCode {
        //    get {
        //        return _DisplayCurrCode;
        //    }
        //    set {
        //        _DisplayCurrCode = value;
        //    }
        //}

        private bool _CurrRateIsEnabled;
        public bool CurrRateIsEnabled {
            get {
                return _CurrRateIsEnabled;
            }
            set {
                _CurrRateIsEnabled = value;
                RaisePropertyChanged("CurrRateIsEnabled");
            }
        }

        //private decimal _wDebitAmt;
        public decimal? wDebitAmt {
            get {
                return (wBalType == 'D') ? (wVouAmt == null ? 0 : (decimal)wVouAmt) : 0;
            }
            set {
                if (wVouAmt != null && wBalType == 'C' && value == null)
                    return;

                wBalType = 'D';
                wVouAmt = value;
                wVouAmtMain = Math.Round((wVouAmt ?? 0) / ((wCurrRate == null || wCurrRate == 0) ? 1 : (decimal)wCurrRate), 0);
                RaisePropertyChanged("wCreditAmt");
            }
        }

        //private decimal _wCreditAmt;
        public decimal? wCreditAmt {
            get {
                return (wBalType == 'C') ? (wVouAmt == null ? 0 : (decimal)wVouAmt) : 0;
            }
            set {
                if (wVouAmt != null && wBalType == 'D' && value == null)
                    return;

                wBalType = 'C';
                wVouAmt = value;
                wVouAmtMain = Math.Round((wVouAmt ?? 0) / ((wCurrRate == null || wCurrRate == 0) ? 1 : (decimal)wCurrRate), 0);
                RaisePropertyChanged("wDebitAmt");
            }
        }
    }
}
