using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAdditionalExpensesByBookingIdRt : BaseListRt {
        [DataMember]
        public long pwBookingId { get; set; }

        [DataMember]
        public string pLangcd { get; set; }
    }
}

