using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetExpenseRt : BaseListRt {

        [DataMember]
        public List<SetExpenseResult> pLst { get; set; }

    }
}
