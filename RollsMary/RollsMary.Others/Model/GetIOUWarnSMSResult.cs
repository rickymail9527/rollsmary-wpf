using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Others.OthersService {
    public partial class GetIOUWarnSMSResult {
        public bool _wHasChanged = false;
        public bool wHasChanged {
            get {
                return _wHasChanged;
            }
            set {
                _wHasChanged = value;
                RaisePropertyChanged("wHasChanged");
            }
        }

        public string wIsSending {
            get {
                if (wStatus == 'I') {
                    return "Y";
                } else {
                    return "N";
                }
            }
            set { }
        }
    }
}
