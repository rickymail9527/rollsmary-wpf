using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Accounting.AccountingService {

    public partial class GetAccountingConditionResult {
        private decimal _wQueryValue_Real;
        public decimal wQueryValue_Real {
            get { return _wQueryValue_Real; }
            set { _wQueryValue_Real = value; }
        }
        public string wResultValue_Display {
            get {
                return (wResultValue == null ? "" : Math.Round(((Convert.ToDecimal(wResultValue)) * 100), 2).ToString(ConstantString.STR_AMT_FORMAT_SHORT));
            }
        }
    }
}

