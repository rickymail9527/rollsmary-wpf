using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetDeptRequsetRoomRp : BaseRp {
        [DataMember]
        public List<SetDeptRequsetRoomResult> wLst { get; set; }
    }
}