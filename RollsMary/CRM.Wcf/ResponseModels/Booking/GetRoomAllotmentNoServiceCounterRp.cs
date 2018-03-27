using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetRoomAllotmentNoServiceCounterRp : BaseListRp {

        [DataMember]
        public List<GetRoomAllotmentNotServiceCounter_BookingResult> wLst { get; set; }
    }
}