using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetExpenseTypeRp : BaseListRp {

        [DataMember]
        public List<GetExpenseType_BookingResult> wLst { get; set; }
    }
}