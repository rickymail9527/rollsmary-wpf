using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetAirportListForBookingRp : BaseRp {

        [DataMember]
        public List<GetAirportListForBookingResult> wLst { get; set; }
    }
}