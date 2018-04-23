using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingPrivatePlaneRp : BaseRp {
        
        [DataMember]
        public long? pBookingRid { get; set; }

        [DataMember]
        public long? pBookingPrivatePlaneRid { get; set; }
    }
}