using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class ActionRoomBookingDetailsRp : BaseRp {
        [DataMember]
        public List<ActionRoomBookingDetailsResult> wLst { get; set; }

        [DataMember]
        public long? RoomBookingRid { get; set; }

        [DataMember]
        public long? BookingRid { get; set; }

        [DataMember]
        public int? seqNo { get; set; }
    }
}