using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetDeptRespRoomRt : BaseListRt {
        [DataMember]
        public List<SetDeptRespRoomResult> pSetDeptRespRoomModel { get; set; }

        [DataMember]
        public char pReturnResultSet { get; set; }
    }
}
