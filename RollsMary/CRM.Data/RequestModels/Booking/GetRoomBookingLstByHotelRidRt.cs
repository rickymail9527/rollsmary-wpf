using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomBookingLstByHotelRidRt : BaseRt {
        [DataMember]
        public long? pBookingHotelRid { get; set; }

        [DataMember]
        public long? pBookingRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}