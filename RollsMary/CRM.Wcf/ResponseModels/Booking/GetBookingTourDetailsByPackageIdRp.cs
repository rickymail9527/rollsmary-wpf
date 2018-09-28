using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingTourDetailsByPackageIdRp : BaseRp {
        [DataMember]
        public List<GetBookingTourDetailsByPackageIdResult> wLst { get; set; }
    }
}