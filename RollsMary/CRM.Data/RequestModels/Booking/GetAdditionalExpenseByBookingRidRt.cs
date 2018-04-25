using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAdditionalExpenseByBookingRidRt : BaseListRt {
        [DataMember]
        public long pBookingRid { get; set; }
    }
}

