using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelRequestDtlRt : BaseListRt {

        [DataMember]
        public long? pwHotelRequestID { get; set; }
        [DataMember]
        public string pwCodes { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
    }
}