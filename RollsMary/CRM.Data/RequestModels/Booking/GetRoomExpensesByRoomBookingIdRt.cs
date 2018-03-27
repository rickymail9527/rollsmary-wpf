using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomExpensesByRoomBookingIdRt : BaseListRt {
        [DataMember]
        public long pwBookingId { get; set; }
    }
}

