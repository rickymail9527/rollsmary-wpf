using System.Runtime.Serialization;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.DataContext.BaseContext {
    public partial class GetMDAgentNewAssignList_MDDResult {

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

        [DataMember]
        private BitmapImage _wMDBossPhotoImage;
        public BitmapImage wMDBossPhotoImage {
            get {

                return _wMDBossPhotoImage;
            }
            set {
                _wMDBossPhotoImage = value;
            }
        }
    }

}
