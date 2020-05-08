using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ExpenseContext {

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
                return (wEName_Last + wEName_First);
            }
            set { _wHolderEName = value; }
        }

        private string __wShowCardCode = "*";
        [DataMember]
        public string wShowCardCode {
            get { return __wShowCardCode ?? "*"; }
            set { __wShowCardCode = value; }
        }

        private string __wShowHolderCName = "*";
        [DataMember]
        public string wShowHolderCName {
            get { return __wShowHolderCName ?? "*"; }
            set { __wShowHolderCName = value; }
        }

        private string __wShowBirthDate = "*";
        [DataMember]
        public string wShowBirthDate {
            get { return __wShowBirthDate ?? "*"; }
            set { __wShowBirthDate = value; }
        }

        private string __wShowIDNo = "*";
        [DataMember]
        public string wShowIDNo {
            get { return __wShowIDNo ?? "*"; }
            set { __wShowIDNo = value; }
        }

        private string __wShowCountryCode = "*";
        [DataMember]
        public string wShowCountryCode {
            get { return __wShowCountryCode ?? "*"; }
            set { __wShowCountryCode = value; }
        }

        private string __wShowTelNo = "*";
        [DataMember]
        public string wShowTelNo {
            get { return __wShowTelNo ?? "*"; }
            set { __wShowTelNo = value; }
        }
    }
}