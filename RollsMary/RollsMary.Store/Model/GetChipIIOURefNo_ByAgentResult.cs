namespace RollsMary.Store.StoreService {
    public partial class GetChipIIOURefNo_ByAgentResult {
        private bool _wSelected = false;
        public bool wSelected {
            get {
                return _wSelected;
            }
            set {
                _wSelected = value;
                RaisePropertyChanged("wSelected");
            }
        }
    }
}
