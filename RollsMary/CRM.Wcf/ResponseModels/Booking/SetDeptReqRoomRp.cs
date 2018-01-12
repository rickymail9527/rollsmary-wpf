using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetDeptReqRoomRp : BaseListRp {
        [DataMember]
        public List<SetDeptReqRoomResult> wLst { get; set; }
    }
}