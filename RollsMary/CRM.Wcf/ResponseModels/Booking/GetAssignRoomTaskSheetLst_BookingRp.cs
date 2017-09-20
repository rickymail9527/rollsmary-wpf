using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAssignRoomTaskSheetLst_BookingRp : BaseListRp {
        [DataMember]
        public List<GetAssignRoomTaskSheetLst_BookingResult> wLst { get; set; }
    }
}