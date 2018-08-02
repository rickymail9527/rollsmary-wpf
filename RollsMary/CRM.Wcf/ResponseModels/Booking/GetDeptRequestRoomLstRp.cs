using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRequestRoomLstRp : BaseRp {
        [DataMember]
        public List<GetDeptRequestRoomLstResult> wLst { get; set; }
    }
}