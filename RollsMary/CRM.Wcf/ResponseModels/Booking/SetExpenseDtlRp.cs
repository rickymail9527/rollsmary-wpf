using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetExpenseDtlRp : BaseListRp {

        [DataMember]
        public List<SetExpenseDtlResult> wLst { get; set; }
    }
}