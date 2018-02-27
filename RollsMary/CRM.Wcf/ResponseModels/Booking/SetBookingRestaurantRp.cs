using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetBookingRestaurantRp : BaseListRp {
        [DataMember]
        public List<SetBookingRestaurantResult> rLst { get; set; }
    }
}