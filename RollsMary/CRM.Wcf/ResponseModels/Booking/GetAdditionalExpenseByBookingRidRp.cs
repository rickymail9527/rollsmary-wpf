using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetAdditionalExpenseByBookingRidRp : BaseListRp {

        [DataMember]
        public List<GetAdditionalExpenseByBookingRidResult> wLst { get; set; }
    }
}