using System.Data.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.WebApiOperateDbContext {
    public partial class GetCustPhotoByDocumentResult {
        private byte[] __wFileDataByte;

        [DataMember]
        public byte[] wFileDataByte {
            get {
                Binary bin = wFileData;
                return bin.ToArray();
            }
            set { }
        }
    }
}
