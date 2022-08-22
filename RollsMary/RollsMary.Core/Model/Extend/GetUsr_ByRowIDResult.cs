namespace RollsMary.Core.CoreService {
    partial class GetUsr_ByRowIDResult {


        private string _wPwd;

        public string wPwd {
            get { return _wPwd; }
            set {
                if (!ReferenceEquals(_wPwd, value)) {
                    _wPwd = value;
                    this.RaisePropertyChanged("wPwd");
                }

            }
        }

        private string _wConfPwd;

        public string wConfPwd {
            get { return _wConfPwd; }
            set {
                if (!ReferenceEquals(_wConfPwd, value)) {
                    _wConfPwd = value;
                    this.RaisePropertyChanged("wConfPwd");
                }

            }
        }

        private string _wNewPwd;
        public string wNewPwd {
            get { return _wNewPwd; }
            set {
                if (!ReferenceEquals(_wNewPwd, value)) {
                    _wNewPwd = value;
                    this.RaisePropertyChanged("wNewPwd");
                }

            }
        }
    }
}
