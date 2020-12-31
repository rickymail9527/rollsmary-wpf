using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class SetIVRActionVerifyRequestDtlRp : BaseListRp {
        [DataMember]
        public long RowId { get; set; }
    }
}