using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCheckInPassengeByAirBookingNoRt : BaseListRt {
        [DataMember]
        public long pwAirTicketPassengerInfoId { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
    }
}