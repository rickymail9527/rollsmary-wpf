using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingAdditionalExpensesRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }
    }
}