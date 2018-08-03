using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    public class GetShowTicketPriceByBookingShowIdRt : BaseRt {
        [DataMember]
        public long pShowRid { get; set; }

        [DataMember]
        public long pBookingShowRid { get; set; }
    }
}
