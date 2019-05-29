using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRoomActionLogByDeptRespRoomRidRp : BaseRp {
        [DataMember]
        public List<GetDeptRoomActionLogByDeptRespRoomRidResult> wLst { get; set; }
    }
}