using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels {
    [DataContract]
    public class CountRp : BaseRp {
        [DataMember]
        public int? Count { get; set; }
    }
}