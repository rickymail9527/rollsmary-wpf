using RollsMary.Share.Resources;

namespace RollsMary.Place.PlaceService {

    public partial class GetTableDtl_ByRowIdResult {
        private string _wDisplayName;

        public string wDisplayName {
            get {
                string _rtn = string.Empty;
                if (!string.IsNullOrEmpty(wRoomCName))
                    _rtn = wRoomCName + Lang.txtRoom + " - ";

                _rtn += wTableCName;
                return _rtn;
            }
            set {
                _wDisplayName = value;
            }
        }
    }
}