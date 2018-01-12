using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetDeptResponseRoomRt : BaseListRt {
        [DataMember]
        public List<SetDeptResponseRoomResult> pSetDeptRespRoomModel { get; set; }

        [DataMember]
        public char pReturnResultSet { get; set; }
    }
}
