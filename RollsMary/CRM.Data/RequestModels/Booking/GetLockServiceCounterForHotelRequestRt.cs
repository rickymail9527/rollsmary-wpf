using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    public class GetLockServiceCounterForHotelRequestRt : BaseListRt {
        [DataMember]
        public long wHotelRequestRid { get; set; }
    }
}
