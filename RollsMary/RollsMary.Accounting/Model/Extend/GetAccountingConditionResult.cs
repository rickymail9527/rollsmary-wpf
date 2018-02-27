using System;

namespace RollsMary.Accounting.AccountingService {

    public partial class GetAccountingConditionResult {
        private decimal _wQueryValue_Real;
        public decimal wQueryValue_Real {
            get { return _wQueryValue_Real; }
            set { _wQueryValue_Real = value; }
        }
        public decimal wResultValue_Display {
            get {
                return (wResultValue == null ? 0 : Math.Round(((Convert.ToDecimal(wResultValue)) * 100), 2));
            }
        }
    }
}

