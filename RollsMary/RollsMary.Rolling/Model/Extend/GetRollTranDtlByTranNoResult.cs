namespace RollsMary.Rolling.RollingService {
    public partial class GetRollTranDtlByTranNoResult {

        public string wYearMth {
            get {

                return wYear + wMonth;
            }
        }

        private bool _wProgramCentreDisabled;

        public bool wProgramCentreEnabled {
            get {

                return _wProgramCentreDisabled;
            }
            set { _wProgramCentreDisabled = value; }
        }
    }

}
