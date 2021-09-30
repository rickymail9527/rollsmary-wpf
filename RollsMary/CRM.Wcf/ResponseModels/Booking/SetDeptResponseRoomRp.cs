using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetDeptResponseRoomRp : BaseRp {
        [DataMember]
        public List<SetDeptResponseRoomResult> wLst { get; set; }
    }
}