using System.Windows.Media.Imaging;

namespace RollsMary.Place.PlaceService {
    public partial class GetRollTranInForPlaceByCageV2Result {

        public bool wShowCompanyGroup {
            get {
                if ((wIsGrpFirst ?? ' ') == 'Y' && (wIsCageFirst ?? ' ') == 'Y')
                    return true;
                else
                    return false;
            }
        }

        public bool wShowCage {
            get {
                if ((wIsGrpFirst ?? ' ') == 'N' && (wIsCageFirst ?? ' ') == 'Y')
                    return true;
                else
                    return false;
            }
        }

        public string wAgentCardCode {
            get {
                return string.Format("{0}{1}", wAgentCode_Display, wCardCode);
            }
        }

        public string wIsSmsEnabled {
            get {
                string _rtn = "N";
                if (wStatus_Place == 'C' && wStatus == 'C' && (wStatus_SMS == null || wStatus_SMS == '\0')) {
                    _rtn = "Y";
                }
                return _rtn;
            }
            set { }
        }

        private BitmapImage _wPhotoImage;
        public BitmapImage wPhotoImage {
            get {

                return _wPhotoImage;
            }
            set {
                _wPhotoImage = value;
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


        public string wPhotoStrokeColor {
            get {
                string _rtn = "Transparent";
                if (!string.IsNullOrEmpty(wMDBossCName)) {
                    _rtn = "#682626";
                }
                return _rtn;
            }
            set { }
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
