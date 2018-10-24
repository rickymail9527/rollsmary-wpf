using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelChangeByBookingRoomRidRt : BaseRt {
        [DataMember]
        public long pBookingRoomRid { get; set; }

        [DataMember]
        public bool pIsForChangeCheckIn { get; set; }

        [DataMember]
        public long pHotelChangeRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}