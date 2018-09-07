namespace RollsMary.Store.StoreService {
    public partial class GetChipIIOURefNo_ByAgentAllResult {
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

        private long _wChipTranMappingRID;
        public long wChipTranMappingRID {
            get {
                return _wChipTranMappingRID;
            }
            set {
                _wChipTranMappingRID = value;
                RaisePropertyChanged("wChipTranMappingRID");
            }
        }
    }
}
