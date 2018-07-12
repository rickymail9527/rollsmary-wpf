using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetExpenseSubtypeRp : BaseRp {

        [DataMember]
        public List<GetExpenseSubtype_BookingResult> wLst { get; set; }
    }
}