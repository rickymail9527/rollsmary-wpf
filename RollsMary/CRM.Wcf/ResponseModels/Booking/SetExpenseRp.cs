using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetExpenseRp : BaseListRp {

        [DataMember]
        public List<SetExpenseResult> wLst { get; set; }
    }
}