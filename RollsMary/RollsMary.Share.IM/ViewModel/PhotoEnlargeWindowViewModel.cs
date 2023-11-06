using System.Windows.Media.Imaging;

namespace RollsMary.Share.IM.ViewModel {
    public class PhotoEnlargeWindowViewModel : MvvmObserver {
        public PhotoEnlargeWindowViewModel() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<BitmapSource>(this, "EnlargePhoto", false, (photo) => {
                Photo = photo;
            });
        }

        private BitmapSource __photo;
        public BitmapSource Photo {
            get { return __photo; }
            set { SetValue(ref __photo, value); }
        }
    }
}
