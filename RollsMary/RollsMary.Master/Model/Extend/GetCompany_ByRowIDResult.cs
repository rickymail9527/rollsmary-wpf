namespace RollsMary.Master.MasterService {
    public partial class GetCompany_ByRowIDResult {
        private string _wPitDialCode = "853";
        public string wPitDialCode {
            get {
                return _wPitDialCode;
            }
            set {
                _wPitDialCode = value;
                RaisePropertyChanged("wPitDialCode");
            }
        }

        private string _wPitTel_Display = "";

        public string wPitTel_Display {
            get {
                return _wPitTel_Display;
            }
            set {
                _wPitTel_Display = value;
                RaisePropertyChanged("wPitTel_Display");
            }
        }
    }
}
