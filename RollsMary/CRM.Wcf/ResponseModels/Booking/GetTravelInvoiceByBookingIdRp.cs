using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetTravelInvoiceByBookingIdRp : BaseListRp {

        [DataMember]
        public List<GetTravelInvoiceByBookingIdResult> wLst { get; set; }
    }
}