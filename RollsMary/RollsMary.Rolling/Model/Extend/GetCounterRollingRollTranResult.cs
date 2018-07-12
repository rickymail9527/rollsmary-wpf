namespace RollsMary.Rolling.RollingService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetCounterRollingRollTranResult {

        public bool wCanCheckout {
            get { return wCageCodeIn == Share.Global.LoginInfo.wCageCodeIn && string.IsNullOrEmpty(wBatchGuid); }
            set { }
        }


    }
}