namespace RollsMary.Expense.ExpenseService {
    public partial class GetAgentCardResult {
        private bool _IsCardCodeEnabled;

        public bool IsCardCodeEnabled {
            get {

                return _IsCardCodeEnabled;
            }
            set {
                _IsCardCodeEnabled = value;
                RaisePropertyChanged("IsCardCodeEnabled");
            }
        }

        private bool _IsHolderCNameEnabled;

        public bool IsHolderCNameEnabled {
            get {

                return _IsHolderCNameEnabled;
            }
            set {
                _IsHolderCNameEnabled = value;
                RaisePropertyChanged("IsHolderCNameEnabled");
            }
        }

        private bool _IsBirthDateEnabled;

        public bool IsBirthDateEnabled {
            get {

                return _IsBirthDateEnabled;
            }
            set {
                _IsBirthDateEnabled = value;
                RaisePropertyChanged("IsBirthDateEnabled");
            }
        }

        private bool _IsIDNoEnabled;

        public bool IsIDNoEnabled {
            get {
                return _IsIDNoEnabled;
            }
            set {
                _IsIDNoEnabled = value;
                RaisePropertyChanged("IsIDNoEnabled");
            }
        }

        private bool _IsCountryCodeEnabled;

        public bool IsCountryCodeEnabled {
            get {

                return _IsCountryCodeEnabled;
            }
            set {
                _IsCountryCodeEnabled = value;
                RaisePropertyChanged("IsCountryCodeEnabled");
            }
        }

        private bool _IsTelNoEnabled;

        public bool IsTelNoEnabled {
            get {

                return _IsTelNoEnabled;
            }
            set {
                _IsTelNoEnabled = value;
                RaisePropertyChanged("IsTelNoEnabled");
            }
        }
    }
}
