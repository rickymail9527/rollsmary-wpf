using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCheckInPassengerDetailListRt : BaseListRt {
        [DataMember]
        public string pwType { get; set; }
        [DataMember]
        public string pwStatus { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
    }
}