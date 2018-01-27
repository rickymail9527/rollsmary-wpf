using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAssignedRoomBookingDetailsRt : BaseListRt {

        [DataMember]
        public long? pHotelRequestId { get; set; }
        [DataMember]
        public char pStatus { get; set; }
    }
}