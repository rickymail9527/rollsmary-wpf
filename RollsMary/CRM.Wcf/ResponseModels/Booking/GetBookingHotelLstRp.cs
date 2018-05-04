using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingHotelLstRp : BaseListRp {
        [DataMember]
        public List<GetBookingHotelLstResult> wLst { get; set; }
    }
}