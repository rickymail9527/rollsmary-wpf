using RollsMary.Share.Global;

namespace RollsMary.Rolling.RollingService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetCounterRollingRollTranResult {

        public bool wCanCheckout {
            get { return wCageCodeIn == LoginInfo.wCageCodeIn && wIsEnableButton; }
            set { }
        }

        public bool wIsEnableButton {
            //Online or Offline data
            get { return !LoginInfo.wIsOffline || wIsOfflineData == 'Y'; }
            set { }
        }


    }
}