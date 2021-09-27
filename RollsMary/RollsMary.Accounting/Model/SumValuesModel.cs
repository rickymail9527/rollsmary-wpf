using GalaSoft.MvvmLight;
using System.Collections.Generic;
using System.ComponentModel;
using System.Runtime.CompilerServices;

namespace RollsMary.Accounting.Model {
    public class SumValuesModel : ObservableObject {
        private string _wCompName;
        public string wCompName {
            get {
                return _wCompName;
            }
            set {
                Set(() => wCompName, ref _wCompName, value);
            }
        }

        private string _wDeptCode;
        public string wDeptCode {
            get {
                return _wDeptCode;
            }
            set {
                Set(() => wDeptCode, ref _wDeptCode, value);
            }
        }

        private decimal _wDebitAmt;
        public decimal wDebitAmt {
            get {
                return _wDebitAmt;
            }
            set {
                Set(() => wDebitAmt, ref _wDebitAmt, value);
            }
        }

        private decimal _wCreditAmt;
        public decimal wCreditAmt {
            get {
                return _wCreditAmt;
            }
            set {
                Set(() => wCreditAmt, ref _wCreditAmt, value);
            }
        }
    }
}
