using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class SetCountbalDtlRp : BaseRp {
        [DataMember]
        public long wData { get; set; }
    }
}