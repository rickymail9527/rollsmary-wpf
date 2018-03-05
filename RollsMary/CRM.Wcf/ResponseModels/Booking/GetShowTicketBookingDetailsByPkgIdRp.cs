using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetShowTicketBookingDetailsByPkgIdRp : BaseListRp {
        [DataMember]
        public List<GetShowTicketBookingDetailsByPkgIdResult> wLst { get; set; }
    }
}