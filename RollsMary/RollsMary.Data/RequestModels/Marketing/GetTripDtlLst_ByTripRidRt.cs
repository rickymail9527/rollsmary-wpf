using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetTripDtlLst_ByTripRidRt : BaseListRt {
        [DataMember]
        public long pTripRid { get; set; }
    }
}
