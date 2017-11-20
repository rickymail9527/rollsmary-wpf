using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetHotelBookingRequestDtlRp : BaseListRp {
        [DataMember]
        public List<SetHotelBookingRequestDtlResult> wLst { get; set; }
    }
}