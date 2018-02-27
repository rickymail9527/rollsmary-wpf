using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingAdditionalExpensesRp : BaseRp {
        [DataMember]
        public List<ActionBookingAdditionalExpensesResult> wLst { get; set; }
        [DataMember]
        public long wBookingId { get; set; }
    }
}