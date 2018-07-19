using System;
using System.Windows.Media.Imaging;

namespace CRM.Share.Model {
    public class ImageExtension {
        public BitmapImage Image { get; set; }

        public string wDocExt { get; set; }
        public long RowID { get; set; }

        public long wRefRID { get; set; }

        public Byte[] wFileData { get; set; }

        public string wDocName { get; set; }

        public string wType { get; set; }

        public long wTmpRID { get; set; }

        public ImageExtension(long RowID, long wRefRID, BitmapImage image, string wDocExt, Byte[] wFileData, string wDocName, long wTmpRID = 0) {
            this.RowID = RowID;
            this.wRefRID = wRefRID;
            this.Image = image;
            this.wDocExt = wDocExt;
            this.wFileData = wFileData;
            this.wDocName = wDocName;
            this.wTmpRID = wTmpRID;
        }
    }
}
