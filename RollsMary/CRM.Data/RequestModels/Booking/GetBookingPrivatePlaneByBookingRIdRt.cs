using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingPrivatePlaneByBookingRIdRt : BaseListRt {
        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }
    }
}
