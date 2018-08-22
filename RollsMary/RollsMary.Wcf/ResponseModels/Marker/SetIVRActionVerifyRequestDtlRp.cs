using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class SetIVRActionVerifyRequestDtlRp : BaseRp {
        [DataMember]
        public long RowID { get; set; }
    }
}