using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetDeptRequsetRoomRt : BaseListRt {
        [DataMember]
        public List<SetDeptRequsetRoomResult> pSetDeptReqRoomModel { get; set; }

        [DataMember]
        public char pReturnResultSet { get; set; }
    }
}
