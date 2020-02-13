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

        private bool _wIsShowCardCode = false;
        [DataMember]
        public bool wIsShowCardCode {
            get { return _wIsShowCardCode; }
            set { _wIsShowCardCode = value; }
        }

        private bool _wIsShowHolderCName = false;
        [DataMember]
        public bool wIsShowHolderCName {
            get { return _wIsShowHolderCName; }
            set { _wIsShowHolderCName = value; }
        }

        private bool _wIsShowBirthDate = false;
        [DataMember]
        public bool wIsShowBirthDate {
            get { return _wIsShowBirthDate; }
            set { _wIsShowBirthDate = value; }
        }

        private bool _wIsShowIDNo = false;
        [DataMember]
        public bool wIsShowIDNo {
            get { return _wIsShowIDNo; }
            set { _wIsShowIDNo = value; }
        }

        private bool _wIsShowCountryCode = false;
        [DataMember]
        public bool wIsShowCountryCode {
            get { return _wIsShowCountryCode; }
            set { _wIsShowCountryCode = value; }
        }

        private bool _wIsShowTelNo = false;
        [DataMember]
        public bool wIsShowTelNo {
            get { return _wIsShowTelNo; }
            set { _wIsShowTelNo = value; }
        }
    }
}