using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptReqRoomListRp : BaseListRp {
        [DataMember]
        public List<GetDeptReqRoomListResult> wLst { get; set; }
    }
}