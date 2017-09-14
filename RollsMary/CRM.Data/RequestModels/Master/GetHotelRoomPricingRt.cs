using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetHotelRoomPricingRt : BaseListRt {
        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }
}