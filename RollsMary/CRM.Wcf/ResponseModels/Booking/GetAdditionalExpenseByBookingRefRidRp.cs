using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAdditionalExpenseByBookingRefRidRp : BaseRp {
        [DataMember]
        public List<GetAdditionalExpenseByBookingRefRidResult> wLst { get; set; }
    }
}