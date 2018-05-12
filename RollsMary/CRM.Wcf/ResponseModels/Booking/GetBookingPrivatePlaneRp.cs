using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
        public class GetBookingPrivatePlaneRp : BaseListRp
        {
            [DataMember]
            public List<GetBookingPrivatePlaneResult> wLst { get; set; }
        }
}