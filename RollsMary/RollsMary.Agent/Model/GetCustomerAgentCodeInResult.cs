namespace RollsMary.Agent.AgentService {
    public partial class GetCustomerAgentCodeInResult {
        private string _wSelected;

        public string wSelected {
            get { return _wSelected; }
            set {
                if (!ReferenceEquals(_wSelected, value)) {
                    _wSelected = value;
                    this.RaisePropertyChanged("wSelected");
                }

            }
        }

        private string _wMaster;
        public string wMaster {
            get { return _wMaster; }
            set {
                if (!ReferenceEquals(_wMaster, value)) {
                    _wMaster = value;
                    this.RaisePropertyChanged("wMaster");
                }

            }
        }
    }
}
