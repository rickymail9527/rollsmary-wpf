using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAssignedHotelBookingDetailsRt : BaseListRt {

        [DataMember]
        public long? pHotelRequestRid { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}