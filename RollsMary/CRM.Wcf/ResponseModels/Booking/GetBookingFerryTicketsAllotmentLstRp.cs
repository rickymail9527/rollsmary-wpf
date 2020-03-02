using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetBookingFerryTicketsAllotmentLstRp : BaseRp {
        [DataMember]
        public List<GetBookingFerryTicketsAllotmentLstResult> wLst { get; set; }

    }
}