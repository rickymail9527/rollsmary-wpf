namespace RollsMary.Marketing.MarketingService {
    public partial class GetRoleTargetDtlResult {

        private string _wCategory;
        public string wCategory {
            get { return _wCategory; }
            set {
                _wCategory = value;
                RaisePropertyChanged("wCategory");
            }
        }

    }
}
