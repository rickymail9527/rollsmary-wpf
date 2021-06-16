using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    public class GetRoomNoRt : BaseRt {
        [DataMember]
        public DateTime? pFromDt { get; set; }

        [DataMember]
        public DateTime? pToDt { get; set; }

        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public string pRoomNo { get; set; }

        [DataMember]
        public long? pBookingRoomRid { get; set; }
    }
}
