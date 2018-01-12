using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetDeptReqRoomRt : BaseListRt {
        [DataMember]
        public List<SetDeptReqRoomResult> pSetDeptReqRoomModel { get; set; }

        [DataMember]
        public char pReturnResultSet { get; set; }
    }
}
