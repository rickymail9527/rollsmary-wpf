using System;

namespace RollsMary.Accounting.AccountingService {
    public partial class GetGlCoaLstResult {
        public string wAcctNameDisplay {
            get {
                return wAcctNo + " - " + wAcctName;
            }
        }

        public string wSorting {
            get {
                string[] _strArr = wAcctNo.Split('.');
                string _rtn = "";
                foreach (string _s in _strArr) {
                    int _i = -1;
                    _rtn += (Int32.TryParse(_s, out _i) ? _i.ToString("D2") : _s);
                }
                return _rtn;
            }
        }

        public string wExpireStr {
            get {
                return wIsExpired ? ("exp:" + wExpireYearMth) : "";
            }
        }

        public bool wIsExpired {
            get {
                return int.Parse((wExpireYearMth ?? "20990101")) < int.Parse((DateTime.Now.Year.ToString("D4") + DateTime.Now.Month.ToString("D2")));
            }
        }
    }
}
