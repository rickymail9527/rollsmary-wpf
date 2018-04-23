using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetBaseExcelExportRp : BaseRp {
        [DataMember]
        public byte[] pData { get; set; }
    }
}