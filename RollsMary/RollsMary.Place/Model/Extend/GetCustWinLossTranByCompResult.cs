using System.Windows.Media.Imaging;

namespace RollsMary.Place.PlaceService {
    public partial class GetCustWinLossTranByCompResult {
        public bool wShowMarketLevelType {
            get {
                bool _rtn = false;
                if ((wMarketLevelType ?? "EMPTY") != "EMPTY")
                    _rtn = true;
                return _rtn;
            }
        }

        private BitmapImage _wMDBossPhotoImage;
        public BitmapImage wMDBossPhotoImage {
            get {

                return _wMDBossPhotoImage;
            }
            set {
                _wMDBossPhotoImage = value;
            }
        }

        public string wHasMDBoss {
            get {
                string _rtn = "N";
                if (!string.IsNullOrEmpty(wMDBossCName)) {
                    _rtn = "Y";
                }
                return _rtn;
            }
            set { }
        }

        public string wMDFontColor {
            get {
                string _rtn = "#c4c4c4";
                if (!string.IsNullOrEmpty(wMDBossCName)) {
                    _rtn = "#682626";
                }
                return _rtn;
            }
            set { }
        }

    }
}
