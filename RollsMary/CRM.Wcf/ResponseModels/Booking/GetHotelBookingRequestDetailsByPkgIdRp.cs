using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetHotelBookingRequestDetailsByPkgIdRp : BaseListRp {
        [DataMember]
        public List<GetHotelBookingRequestDetailsByPkgIdResult> wLst { get; set; }
    }
}