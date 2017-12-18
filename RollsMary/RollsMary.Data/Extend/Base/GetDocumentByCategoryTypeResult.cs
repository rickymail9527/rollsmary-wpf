using System.Runtime.Serialization;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.DataContext.BaseContext {

    public partial class GetDocumentByCategoryTypeResult {
        private byte[] __wFileDataByte;
        private BitmapSource __WateMarkPhoto;

        [DataMember]
        public byte[] wFileDataByte {
            get {
                //Binary bin = wFileData;
                //return bin.ToArray();
                return __wFileDataByte;
            }
            set { __wFileDataByte = value; }
        }

        [DataMember]
        public BitmapSource WateMarkPhoto {
            get { return __WateMarkPhoto; }
            set { __WateMarkPhoto = value; }
        }
    }
}