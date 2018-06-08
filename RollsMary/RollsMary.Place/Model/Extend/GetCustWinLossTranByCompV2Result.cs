using RollsMary.Share.Global;

namespace RollsMary.Place.PlaceService {
    public partial class GetCustWinLossTranByCompV2Result {
        public bool wIsEnableButton {
            //Online or Offline data
            get { return !LoginInfo.wIsOffline || wIsOfflineData == 'Y'; }
            set { }
        }
    }
}
