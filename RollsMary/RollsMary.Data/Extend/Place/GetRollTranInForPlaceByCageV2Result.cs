using System;
using System.Runtime.Serialization;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.DataContext.PlaceContext {
    public partial class GetRollTranInForPlaceByCageV2Result {
        private bool __wShowMarketLevelType = false;
        private int __wDaysCreated = 999;
        private bool __wShowHighly_Valued = false;

        [DataMember]
        public int wDaysCreated {
            get {
                if (wCreateDate == null)
                    return 999;
                return DateTime.UtcNow.AddHours(8).Subtract(wCreateDate.Value).Days;
            }
            set { __wDaysCreated = value; }
        }

        [DataMember]
        public bool wShowMarketLevelType {
            get {

                if ((wMarketLevelType ?? "EMPTY") != "EMPTY")
                    __wShowMarketLevelType = true;
                return __wShowMarketLevelType;
            }
            set { __wShowMarketLevelType = value; }
        }

        [DataMember]
        public bool wShowHighly_Valued {
            get {

                if (wIsHighly_Valued == "Y")
                    __wShowHighly_Valued = true;
                else
                    __wShowHighly_Valued = false;

                return __wShowHighly_Valued;
            }
            set { __wShowHighly_Valued = value; }
        }


        private bool __wIsCustomerExist = false;
        [DataMember]
        public bool wIsCustomerExist {
            get { return __wIsCustomerExist; }
            set { __wIsCustomerExist = value; }
        }

        private string __wAgentCardCode_Display;
        [DataMember]
        public string wAgentCardCode_Display {
            get {
                __wAgentCardCode_Display = wAgentCode_Display + wCardCode;
                return __wAgentCardCode_Display;
            }
            set { __wAgentCardCode_Display = value; }
        }
        private BitmapImage _wPhotoImageSizeS;
        [DataMember]
        public BitmapImage wPhotoImageSizeS {
            get {

                return _wPhotoImageSizeS;
            }
            set {
                _wPhotoImageSizeS = value;
            }
        }

        private string _wPhotoGuid;
        [DataMember]
        public string wPhotoGuid {
            get {

                return _wPhotoGuid;
            }
            set {
                _wPhotoGuid = value;
            }
        }

        private BitmapImage _wPhotoImageSizeM;
        [DataMember]
        public BitmapImage wPhotoImageSizeM {
            get {

                return _wPhotoImageSizeM;
            }
            set {
                _wPhotoImageSizeM = value;
            }
        }

        private BitmapImage _wMDBossPhotoImage;
        [DataMember]
        public BitmapImage wMDBossPhotoImage {
            get {

                return _wMDBossPhotoImage;
            }
            set {
                _wMDBossPhotoImage = value;

            }

        }

        private string _wMDBossNickNameDisplay;
        [DataMember]
        public string wMDBossNickNameDisplay {
            get {
                if (!string.IsNullOrEmpty(wMDBossNickName))
                    _wMDBossNickNameDisplay = "(" + wMDBossNickName + ")";

                return _wMDBossNickNameDisplay;
            }
            set { _wMDBossNickNameDisplay = value; }
        }



        private bool _wIsSelected;
        [DataMember]
        public bool wIsSelected {
            get {

                return _wIsSelected;
            }
            set {
                _wIsSelected = value;
            }
        }

        private bool _IsShowSubCustomer;
        [DataMember]
        public bool IsShowSubCustomer {
            get {

                return _IsShowSubCustomer;
            }
            set {
                _IsShowSubCustomer = value;
            }
        }

        private string _wWinLossColor;
        [DataMember]
        public string wWinLossColor {
            get {
                string _wWinLossColor = "Black";

                if (wCustWinLoss != null && wCustWinLoss > 0) _wWinLossColor = "#3cc0a9";
                else if (wCustWinLoss != null && wCustWinLoss < 0) _wWinLossColor = "#f15454";
                return _wWinLossColor;
            }
            set {
                _wWinLossColor = value;
            }
        }

        private string _wCheckInInfo;
        [DataMember]
        public string wCheckInInfo {
            get {

                return _wCheckInInfo;
            }
            set {
                _wCheckInInfo = value;
            }
        }

        private bool _wIsShowCaptical = false;
        [DataMember]
        public bool wIsShowCaptical {
            get {
                if (wStatus == 'O') {
                    _wIsShowCaptical = true;
                } else if (wStatus == 'C') {
                    _wIsShowCaptical = false;
                }
                return _wIsShowCaptical;
            }
            set {
                _wIsShowCaptical = value;
            }
        }

        private bool _wIsShowRolling = false;
        [DataMember]
        public bool wIsShowRolling {
            get {
                if (wStatus == 'O') {
                    _wIsShowRolling = true;
                } else if (wStatus == 'C') {
                    _wIsShowRolling = false;
                }
                return _wIsShowRolling;
            }
            set {
                _wIsShowRolling = value;
            }
        }

        private bool _wIsShowWinLoss = false;
        [DataMember]
        public bool wIsShowWinLoss {
            get {
                if (wStatus == 'O') {
                    _wIsShowWinLoss = true;
                } else if (wStatus == 'C') {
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
