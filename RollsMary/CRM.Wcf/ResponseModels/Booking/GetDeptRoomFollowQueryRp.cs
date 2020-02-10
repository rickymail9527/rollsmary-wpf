using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRoomFollowQueryRp : BaseRp {
        public List<GetDeptRoomFollowQueryResult> wLst { get; set; }
    }
}