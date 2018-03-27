
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MarketingContext {
    public partial class GetEAgentMDOtherInfoResult {

        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        private string _wFromYear;
        [DataMember]
        public string wFromYear {

            get {
                if (_wFromYear == null && wStartDateTime != null)
                    _wFromYear = wStartDateTime.Value.Year.ToString();
                return _wFromYear;
            }
            set {
                _wFromYear = value;

            }
        }

        private string _wFromMonth;
        [DataMember]
        public string wFromMonth {

            get {
                if (_wFromMonth == null && wStartDateTime != null)
                    _wFromMonth = wStartDateTime.Value.Month.ToString();
                return _wFromMonth;
            }
            set {
                _wFromMonth = value;

            }
        }

        private string _wToYear;
        [DataMember]
        public string wToYear {

            get {
                if (_wToYear == null && wEndDateTime != null)
                    _wToYear = wEndDateTime.Value.Year.ToString();
                return _wToYear;
            }
            set {
                _wToYear = value;

            }
        }

        private string _wToMonth;
        [DataMember]
        public string wToMonth {

            get {
                if (_wToMonth == null && wEndDateTime != null)
                    _wToMonth = wEndDateTime.Value.Year.ToString();
                return _wToMonth;
            }
            set {
                _wToMonth = value;
            }
        }
    }
}
