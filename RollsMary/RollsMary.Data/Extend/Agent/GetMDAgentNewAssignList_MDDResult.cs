using System.Runtime.Serialization;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.DataContext.AgentContext {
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

    }

}
