using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetAssignedRoomBookingDetailsRp : BaseListRp {
        [DataMember]
        public List<GetAssignedRoomBookingDetailsResult> wLst { get; set; }
    }
}