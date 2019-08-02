

namespace RollsMary.Rolling.RollingService {
    public partial class GetRollingCenterDetailsLstResult {
        private string __wTmpStatus;
        public string wTmpStatus {
            get {
                if (wIsSuspend == "Y" && wCardStatus == 'O' && wStatus == 'O') {
                    __wTmpStatus = "OR";
                } else {
                    __wTmpStatus = wStatus.ToString();
                }

                return __wTmpStatus;
            }
            set { }
        }
		private bool __wIsSelected = false;
        public bool wIsSelected { get { return __wIsSelected; } set { __wIsSelected = value; RaisePropertyChanged("wIsSelected"); } }

        private System.Collections.Generic.List<GetRollingCenterPitLstResult> _wPitTranSubList;
        public System.Collections.Generic.List<GetRollingCenterPitLstResult> wPitTranSubList
        {
            get
            {

                return _wPitTranSubList;
            }
            set
            {
                _wPitTranSubList = value;
                RaisePropertyChanged("wPitTranSubList");
            }
        }
    }
}
