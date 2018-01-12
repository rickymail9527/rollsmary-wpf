using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRequsetRoomLstRp : BaseListRp {
        [DataMember]
        public List<GetDeptRequsetRoomLstResult> wLst { get; set; }
    }
}