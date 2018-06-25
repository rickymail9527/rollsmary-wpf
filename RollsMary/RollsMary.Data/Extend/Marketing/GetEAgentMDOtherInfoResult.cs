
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
                if (_wFromMonth == null && wStartDateTime != null) {
                    string _mth = wStartDateTime.Value.Month.ToString();
                    _wFromMonth = _mth.Length == 1 ? "0" + _mth : _mth;
                }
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
                if (_wToMonth == null && wEndDateTime != null) {
                    string _mth = wEndDateTime.Value.Month.ToString();

                    _wToMonth = _mth.Length == 1 ? "0" + _mth : _mth;
                }
                return _wToMonth;
            }
            set {
                _wToMonth = value;
            }
        }
        private bool _wIsEnableOtherCasino = false;
        [DataMember]
        public bool wIsEnableOtherCasino {
            get {
                if (wOtherComp == "OTHER") _wIsEnableOtherCasino = true;
                return _wIsEnableOtherCasino;
            }
            set { _wIsEnableOtherCasino = value; }
        }
    }
}
