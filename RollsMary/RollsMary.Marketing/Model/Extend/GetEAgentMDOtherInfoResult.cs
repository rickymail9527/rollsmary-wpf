namespace RollsMary.Marketing.MarketingService {
    public partial class GetEAgentMDOtherInfoResult {



        private string _RecordState = "N";

        public string RecordState {

            get {

                return _RecordState;
            }
            set {
                _RecordState = value;
                RaisePropertyChanged("RecordState");
            }
        }

        private string _wFromYear;

        public string wFromYear {

            get {
                if (_wFromYear == null && wStartDateTime != null)
                    _wFromYear = wStartDateTime.Year.ToString();
                return _wFromYear;
            }
            set {
                _wFromYear = value;
                RaisePropertyChanged("wFromYear");
            }
        }

        private string _wFromMonth;

        public string wFromMonth {

            get {
                if (_wFromMonth == null && wStartDateTime != null)
                    _wFromMonth = wStartDateTime.Month.ToString();
                return _wFromMonth;
            }
            set {
                _wFromMonth = value;
                RaisePropertyChanged("wFromMonth");
            }
        }

        private string _wToYear;

        public string wToYear {

            get {
                if (_wToYear == null && wEndDateTime != null)
                    _wToYear = wEndDateTime.Year.ToString();
                return _wToYear;
            }
            set {
                _wToYear = value;
                RaisePropertyChanged("wToYear");
            }
        }

        private string _wToMonth;

        public string wToMonth {

            get {
                if (_wToMonth == null && wEndDateTime != null)
                    _wToMonth = wEndDateTime.Year.ToString();
                return _wToMonth;
            }
            set {
                _wToMonth = value;
                RaisePropertyChanged("wToMonth");
            }
        }


    }
}

