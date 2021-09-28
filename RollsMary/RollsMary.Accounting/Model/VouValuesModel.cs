using GalaSoft.MvvmLight;
using System.Collections.Generic;
using System.ComponentModel;
using System.Runtime.CompilerServices;

namespace RollsMary.Accounting.Model {
    public class VouValuesModel : ObservableObject {
        private string _wCurrCode;
        public string wCurrCode {
            get {
                return _wCurrCode;
            }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);
            }
        }

        private decimal _wVouAmtc;
        public decimal wVouAmtC {
            get {
                return _wVouAmtc;
            }
            set {
                Set(() => wVouAmtC, ref _wVouAmtc, value);
            }
        }

        private decimal _wVouAmtD;
        public decimal wVouAmtD {
            get {
                return _wVouAmtD;
            }
            set {
                Set(() => wVouAmtD, ref _wVouAmtD, value);
            }
        }
    }
}
