using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetAssignedHotelBookingDetailsRp : BaseListRp {
        [DataMember]
        public List<GetAssignedHotelBookingDetailsResult> wLst { get; set; }
    }
}