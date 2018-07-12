using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetDeptRequsetRoomRt : BaseRt {
        [DataMember]
        public List<SetDeptRequsetRoomResult> pSetDeptReqRoomModel { get; set; }

        [DataMember]
        public char pReturnResultSet { get; set; }
    }
}
