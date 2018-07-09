using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAssignedRoomBookingDetailsRt : BaseRt {

        [DataMember]
        public long? pHotelRequestRid { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}