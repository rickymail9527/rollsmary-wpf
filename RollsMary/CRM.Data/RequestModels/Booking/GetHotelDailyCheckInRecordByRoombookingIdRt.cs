using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelDailyCheckInRecordByRoombookingIdRt : BaseRt {
        [DataMember]
        public long pBookingRoomRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}