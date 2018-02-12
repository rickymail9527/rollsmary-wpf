using System.Runtime.Serialization;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.DataContext.BaseContext {
    public partial class GetMDAgentList_MDD_V2Result {
        private BitmapImage _wPhotoImage;

        [DataMember]
        public BitmapImage wPhotoImage {
            get {

                return _wPhotoImage;
            }
            set {
                _wPhotoImage = value;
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

        private bool _wIsLoadedToolTips = false;
        [DataMember]
        public bool wIsLoadedToolTips {
            get {

                return _wIsLoadedToolTips;
            }
            set {
                _wIsLoadedToolTips = value;
            }
        }







    }
}
