using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetRouteRp : BaseRp {

        [DataMember]
        public List<GetRoute_BookingResult> wLst { get; set; }
    }
}