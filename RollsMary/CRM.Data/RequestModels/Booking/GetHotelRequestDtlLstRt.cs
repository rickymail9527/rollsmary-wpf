using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelRequestDtlLstRt : BaseListRt {
        [DataMember]
        public string pHotelRequestRids { get; set; }
    }
}
