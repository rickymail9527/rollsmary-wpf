using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels {
    [DataContract]
    public class BoolRp : BaseRp {
        [DataMember]
        public bool? Result { get; set; }
    }
}