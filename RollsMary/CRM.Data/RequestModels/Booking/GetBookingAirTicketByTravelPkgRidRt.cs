using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetBookingAirTicketByTravelPkgRidRt : BaseListRt {
        [DataMember]
        public long pTravelPkgRid { get; set; }
    }
}
