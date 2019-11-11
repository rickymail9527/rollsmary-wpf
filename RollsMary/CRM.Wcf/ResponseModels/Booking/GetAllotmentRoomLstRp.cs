using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAllotmentRoomLstRp : BaseRp {
        [DataMember]
        public List<GetAllotmentRoomLstForBookingResult> wLst { get; set; }
    }
}