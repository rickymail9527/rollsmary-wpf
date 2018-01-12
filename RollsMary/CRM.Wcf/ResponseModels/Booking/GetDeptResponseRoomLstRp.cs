using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptResponseRoomLstRp : BaseListRp {
        [DataMember]
        public List<GetDeptResponseRoomLstResult> wLst { get; set; }
    }
}