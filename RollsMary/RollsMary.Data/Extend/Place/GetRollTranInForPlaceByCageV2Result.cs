using System.Runtime.Serialization;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.DataContext.PlaceContext {
    public partial class GetRollTranInForPlaceByCageV2Result {
        private bool __wShowMarketLevelType = false;
        [DataMember]
        public bool wShowMarketLevelType {
            get {

                if ((wMarketLevelType ?? "EMPTY") != "EMPTY")
                    __wShowMarketLevelType = true;
                return __wShowMarketLevelType;
            }
            set { __wShowMarketLevelType = value; }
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
    }
}
