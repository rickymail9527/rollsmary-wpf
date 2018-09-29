using CRM.Data.DataContext.BookingDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetTicketCollectionByBookingRidRp : BaseRp {
        [DataMember]
        public List<GetTicketCollectionByBookingRidResult> wLst { get; set; }
    }

}