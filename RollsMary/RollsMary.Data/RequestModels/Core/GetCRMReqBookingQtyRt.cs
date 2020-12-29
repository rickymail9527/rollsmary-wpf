using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetCRMReqBookingQtyRt : BaseListRt {
        [DataMember]
        public long pUserRid { get; set; }
    }
}
