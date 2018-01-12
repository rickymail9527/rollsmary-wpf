using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetDeptRequsetRoomRp : BaseListRp {
        [DataMember]
        public List<SetDeptRequsetRoomResult> wLst { get; set; }
    }
}