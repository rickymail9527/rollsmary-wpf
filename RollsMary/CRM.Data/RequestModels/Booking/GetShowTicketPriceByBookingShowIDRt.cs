using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    public class GetShowTicketPriceByBookingShowIdRt : BaseListRt
    {
        [DataMember]
        public long ShowId { get; set; }

        [DataMember]
        public long BookingShowId { get; set; }
    }
}
