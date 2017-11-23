using RollsMary.Share.Resources;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.PlaceContext {
    public partial class GetCustWinLossTranByCompV2Result {
        private string _wSeatStr = "";
        private string _wWinLossTxtColor = "Black";
        private string _wTravelStatusStr = "";
        private bool _wIsRollTranKey = false;


        [DataMember]
        public string wSeatStr {
            get {
                if (wSeatType != null) {
                    _wSeatStr = wSeatType == "SIT" ? Lang.txtSitting : Lang.txtStanding;
                    if (wSeatID != null) {
                        _wSeatStr = wSeatID.ToString() + " " + _wSeatStr;
                    }

                }

                return _wSeatStr;
            }
            set { _wSeatStr = value; }
        }

        [DataMember]
        public string wWinLossTxtColor {
            get {
                if (wWinLossHKD > 0) {
                    _wWinLossTxtColor = "#f15454";

                } else if (wWinLossHKD < 0) {
                    _wWinLossTxtColor = "#5ecbb8";

                }

                return _wWinLossTxtColor;
            }
            set { _wWinLossTxtColor = value; }
        }

        [DataMember]
        public string wTravelStatusStr {
            get {

                _wTravelStatusStr = wIsTrip == "Y" ? Lang.txtHasTrip : Lang.txtHasNoTrip;


                return _wTravelStatusStr;
            }
            set { _wTravelStatusStr = value; }
        }

        [DataMember]
        public bool wIsRollTranKey {
            get {
                if (wCapitalRemark_IPad != "" && wCapitalRemark_IPad != wCapitalRemark)
                    _wIsRollTranKey = true;

                return _wIsRollTranKey;
            }
            set { _wIsRollTranKey = value; }


        }
    }
}
