using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Windows;

namespace RollsMary.Data.DataContext.VIPContext {
    public partial class GetVIPRollTranResult {
        [DataMember]
        private bool _wRollTranChecked = false;
        public bool wRollTranChecked {
            get { return _wRollTranChecked; }
            set { _wRollTranChecked = value; }
        }


        [DataMember]
        private string _wAgentIdentity = "";
        public string wAgentIdentity {
            get {
                return wAgentType + " | " + wTitle; 
            }
            set { _wAgentIdentity = value; }
        }

        [DataMember]
        private string _wRollingKey_Display = "";
        public string wRollingKey_Display {
            get {
                return wCurrencyCode + " " + wShowType + " | " + wRollingKey;
            }
            set { _wRollingKey_Display = value; }
        }

        [DataMember]
        private bool _wArrowUPVisible = false;
        public bool wArrowUPVisible {
            get {
                if (wWinLoss >= 0)
                    _wArrowUPVisible =  true;
                else
                    _wArrowUPVisible =  false;

                return _wArrowUPVisible;
            }
            set { _wArrowUPVisible = value; }
        }

        [DataMember]
        private bool _wArrowDownVisible = false;
        public bool wArrowDownVisible {
            get {
                if (wWinLoss <= 0)
                    _wArrowDownVisible =  false;
                else
                    _wArrowDownVisible =  true;

                return _wArrowDownVisible;
            }
            set { _wArrowDownVisible = value; }
        }


    }
}
