using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetPassengerDetailsByBookingId_ShareRt : BaseListRt {
        [DataMember]
        public long pBookingRid { get; set; }
        [DataMember]
        public string pwType { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
    }
}
