using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetDeptRespRoomRp : BaseListRp {
        [DataMember]
        public List<SetDeptRespRoomResult> wLst { get; set; }
    }
}