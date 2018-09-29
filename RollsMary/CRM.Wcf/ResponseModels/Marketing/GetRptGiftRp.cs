using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetRptGiftRp : BaseListRp {
        [DataMember]
        public byte[] pData { get; set; }
    }
}