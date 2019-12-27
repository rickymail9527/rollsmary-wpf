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
                //2018-03-13更改顏色  嬴是藍色, 輸是紅色
                if (wWinLossHKD > 0) {
                    _wWinLossTxtColor = "#5ecbb8";

                } else if (wWinLossHKD < 0) {
                    _wWinLossTxtColor = "#f15454";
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

        private bool _wIsShowCaptical = false;
        [DataMember]
        public bool wIsShowCaptical {
            get {
                if (wStatus == 'A') {
                    _wIsShowCaptical = true;
                } else if (wStatus == 'T') {
                    _wIsShowCaptical = false;
                }
                return _wIsShowCaptical;
            }
            set {
                _wIsShowCaptical = value;
            }
        }

        private bool _wIsShowTableCheckOut = false;
        [DataMember]
        public bool wIsShowTableCheckOut {
            get {
                if (wStatus == 'A') {
                    _wIsShowTableCheckOut = true;
                } else if (wStatus == 'T') {
                    _wIsShowTableCheckOut = false;
                }
                return _wIsShowTableCheckOut;
            }
            set {
                _wIsShowTableCheckOut = value;
            }
        }

        private bool _wIsShowWinLoss = false;
        [DataMember]
        public bool wIsShowWinLoss {
            get {
                if (wStatus == 'A') {
                    _wIsShowWinLoss = true;
                } else if (wStatus == 'T') {
                    _wIsShowWinLoss = false;
                }
                return _wIsShowWinLoss;
            }
            set {
                _wIsShowWinLoss = value;
            }
        }
    }
}
