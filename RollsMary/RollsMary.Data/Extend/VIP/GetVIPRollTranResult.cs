using System.Runtime.Serialization;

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
                if (wWinLoss > 0)
                    _wArrowUPVisible = true;
                else
                    _wArrowUPVisible = false;

                return _wArrowUPVisible;
            }
            set { _wArrowUPVisible = value; }
        }

        [DataMember]
        private bool _wArrowDownVisible = false;
        public bool wArrowDownVisible {
            get {
                if (wWinLoss < 0)
                    _wArrowDownVisible = true;
                else
                    _wArrowDownVisible = false;

                return _wArrowDownVisible;
            }
            set { _wArrowDownVisible = value; }
        }

        [DataMember]
        private bool _wNoArrowVisible = false;
        public bool wNoArrowVisible {
            get {
                if (wWinLoss == 0)
                    _wNoArrowVisible = true;
                else
                    _wNoArrowVisible = false;

                return _wNoArrowVisible;
            }
            set { _wNoArrowVisible = value; }
        }


    }
}
