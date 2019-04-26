namespace RollsMary.Rolling.RollingService {
    public partial class GetRollingCenterDetailsLstResult {
        private string __wTmpStatus;
        public string wTmpStatus {
            get {
                if (wIsSuspend == 'Y' && wCardStatus == 'O' && wStatus == 'O') {
                    __wTmpStatus = "OR";
                } else {
                    __wTmpStatus = wStatus.ToString();
                }

                return __wTmpStatus;
            }
            set { }
        }
    }
}
