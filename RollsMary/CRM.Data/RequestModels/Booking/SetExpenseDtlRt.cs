using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetExpenseDtlRt : BaseListRt {

        [DataMember]
        public List<SetExpenseDtlResult> pLst { get; set; }

    }
}
