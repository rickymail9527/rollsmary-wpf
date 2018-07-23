using System.Data.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetOperateCustPhotoByDocumentResult {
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
