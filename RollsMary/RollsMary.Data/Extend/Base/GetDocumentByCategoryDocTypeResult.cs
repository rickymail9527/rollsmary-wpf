using System.Runtime.Serialization;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.DataContext.SUNERP.BaseContext {
    public partial class GetDocumentByCategoryDocTypeResult {
        private byte[] __FileDataByte;
        private BitmapSource __WateMarkPhoto;

        [DataMember]
        public byte[] FileDataByte {
            get {
                //Binary bin = wFileData;
                //return bin.ToArray();
                return __FileDataByte;
            }
            set { __FileDataByte = value; }
        }

        [DataMember]
        public BitmapSource WateMarkPhoto {
            get { return __WateMarkPhoto; }
            set { __WateMarkPhoto = value; }
        }
    }
}
