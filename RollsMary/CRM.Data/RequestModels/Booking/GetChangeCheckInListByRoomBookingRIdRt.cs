using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetChangeCheckInListByRoomBookingRIdRt : BaseListRt {
        [DataMember]
        public long pRoombookingRid { get; set; }
    }
}