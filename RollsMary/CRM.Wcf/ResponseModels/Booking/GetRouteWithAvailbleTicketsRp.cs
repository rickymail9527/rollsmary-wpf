using CRM.Data.DataContext.BookingDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetRouteWithAvailbleTicketsRp : BaseListRp {

        [DataMember]
        public List<GetRouteWithAvailbleTicketsResult> wLst { get; set; }
    }
}