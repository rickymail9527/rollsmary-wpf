using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetRoomNoRp : BaseListRp {
        [DataMember]
        public List<GetRoomNoResult> wLst { get; set; }
    }
}