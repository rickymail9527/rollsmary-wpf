using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetExpenseSubtypeRp : BaseListRp {

        [DataMember]
        public List<GetExpenseSubtype_BookingResult> wLst { get; set; }
    }
}