using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {
    [DataContract]
    public class GetIVRActionVerifyRequestDtlRt : BaseIVRListRt {
        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public long? pIVRActionVerifyRequestRid { get; set; }
    }
}
