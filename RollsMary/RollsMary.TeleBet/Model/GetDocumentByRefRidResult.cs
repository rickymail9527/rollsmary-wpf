using RollsMary.Share.Global;
using System.IO;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.TeleBet.TelebetService {
    public partial class GetDocumentByRefRidResult {
        public BitmapImage AccountImage {
            get {
                if (this.FileData == null) {
                    return null;
                } else {
                    var _image = new BitmapImage();
                    BitmapSource bitmap = (BitmapSource)new System.Windows.Media.ImageSourceConverter().ConvertFrom(this.FileData.Bytes);
                    bitmap = Share.Utils.AddWatermark(bitmap, LoginInfo.wUserId, Color.FromRgb(42, 46, 53));


                    JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                    MemoryStream memoryStream = new MemoryStream();

                    encoder.Frames.Add(BitmapFrame.Create(bitmap));
                    encoder.Save(memoryStream);

                    memoryStream.Position = 0;
                    _image.BeginInit();
                    _image.StreamSource = memoryStream;
                    _image.EndInit();

                    return _image;
                }
            }
        }
    }
}
