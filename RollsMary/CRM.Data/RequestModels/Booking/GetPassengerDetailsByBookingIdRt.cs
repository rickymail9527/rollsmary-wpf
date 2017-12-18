using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPassengerDetailsByBookingIdRt : BaseListRt {
        [DataMember]
        public long pBookingRid { get; set; }
        [DataMember]
        public string pwType { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
    }
}
