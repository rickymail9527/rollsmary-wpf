using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingRestaurantLstRp : BaseListRp {
        [DataMember]
        public List<GetBookingRestaurantLstResult> wLst { get; set; }
    }
}