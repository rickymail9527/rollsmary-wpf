using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptReqRoomLogLstRp : BaseRp {
        [DataMember]
        public List<GetDeptReqRoomLogLstResult> wLst { get; set; }
    }
}