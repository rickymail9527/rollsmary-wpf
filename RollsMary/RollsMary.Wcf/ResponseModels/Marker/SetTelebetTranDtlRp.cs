using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class SetTelebetTranDtlRp : BaseRp {
        [DataMember]
        public long wData { get; set; }
    }
}