using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelRequestPriorityHotelsRt : BaseListRt {
        [DataMember]
        public long pHotelRequestRid { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}