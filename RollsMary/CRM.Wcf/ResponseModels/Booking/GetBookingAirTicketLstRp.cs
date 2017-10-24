using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingAirTicketLstRp : BaseListRp {
        [DataMember]
        public List<GetBookingAirTicketLstResult> wLst { get; set; }
    }
}