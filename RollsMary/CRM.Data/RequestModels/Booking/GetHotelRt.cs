using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelRt : BaseListRt {

        [DataMember]
        public char pStatus { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
    }
}