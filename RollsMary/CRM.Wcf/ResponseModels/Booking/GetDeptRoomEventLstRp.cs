using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRoomEventLstRp : BaseRp {
        [DataMember]
        public List<GetDeptRoomEventLstResult> wLst { get; set; }
    }
}