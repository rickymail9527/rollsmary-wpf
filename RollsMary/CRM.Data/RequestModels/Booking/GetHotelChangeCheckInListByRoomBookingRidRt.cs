using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelChangeCheckInListByRoomBookingRidRt : BaseRt {
        [DataMember]
        public long pRoomBookingRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}