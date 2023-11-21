using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRequestRoomLstByAgentCodeRp : BaseRp {
        [DataMember]
        public List<GetDeptRequestRoomLstByAgentCodeResult> wLst { get; set; }
    }
}