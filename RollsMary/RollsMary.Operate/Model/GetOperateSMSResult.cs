namespace RollsMary.Operate.OperateDbService {
    public partial class GetOperateSMSResult {
        public bool _wHasChanged = false;
        public bool wHasChanged {
            get {
                return _wHasChanged;
            }
            set {
                _wHasChanged = value;
                RaisePropertyChanged("wHasChanged");
            }
        }
    }
}
