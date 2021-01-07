namespace RollsMary.Master.MasterService {
    public partial class GetSMSRecoveryResult {
        private bool _wIsSelected = false;


        public bool wIsSelected {
            get { return _wIsSelected; }
            set {
                _wIsSelected = value;
                RaisePropertyChanged("wIsSelected");
            }
        }
    }
}
