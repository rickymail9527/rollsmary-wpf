using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetCheckInServiceRp : BaseListRp {
        [DataMember]
        public List<GetCheckInServiceResult> wLst { get; set; }
    }
}