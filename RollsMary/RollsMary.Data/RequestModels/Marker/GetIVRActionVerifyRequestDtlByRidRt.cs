using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {
    public class GetIVRActionVerifyRequestDtlByRidRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

    }
}
