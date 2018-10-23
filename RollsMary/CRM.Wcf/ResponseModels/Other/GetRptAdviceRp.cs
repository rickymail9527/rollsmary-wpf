using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetRptAdviceRp : BaseRp {
        [DataMember]
        public byte[] pData { get; set; }
    }
}