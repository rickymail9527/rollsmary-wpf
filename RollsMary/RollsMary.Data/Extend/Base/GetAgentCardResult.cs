using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BaseContext {


    public partial class GetAgentCardResult {
        private string _wHolderCName;

        [DataMember]
        public string wHolderCName {
            get {
                return (wCName_Last + wCName_First);
            }
            set {
                if (!(string.IsNullOrEmpty(wCName_Last)) || !(string.IsNullOrEmpty(wCName_First))) {
                    _wHolderCName = wCName_Last + wCName_First;
                } else
                    _wHolderCName = value;
            }
        }

        private string _wHolderEName;

        [DataMember]
        public string wHolderEName {
            get {
                return _wHolderEName;
            }
            set { _wHolderEName = value; }
        }

        private string _wFullTel;

        [DataMember]
        public string wFullTel {
            get {
                return _wFullTel;
            }
            set { _wFullTel = value; }
        }

        private bool _wIsSend;
        [DataMember]
        public bool wIsSend {
            get {
                return _wIsSend;
            }
            set { wIsSend = value; }
        }


    }
}