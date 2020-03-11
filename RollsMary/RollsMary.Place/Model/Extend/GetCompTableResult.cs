using RollsMary.Share.Resources;

namespace RollsMary.Place.PlaceService {
    public partial class GetCompTableResult {
        public string wUsagedStatus {
            get {
                string _rtn = string.Empty;
                if (wCustomerCount != 0)
                    _rtn = "OCCUPIED";
                else if (wBookingCount != 0)
                    _rtn = "BOOKED";
                else
                    _rtn = "EMPTY";
                return _rtn;
            }
        }

        public string wDisplayName {
            get {
                string _rtn = string.Empty;
                if (!string.IsNullOrEmpty(wRoomCName))
                    _rtn = wRoomCName + Lang.txtRoom + " - ";

                _rtn += wTableCName;
                return _rtn;
            }

            set { ;}
        }
    }
}
