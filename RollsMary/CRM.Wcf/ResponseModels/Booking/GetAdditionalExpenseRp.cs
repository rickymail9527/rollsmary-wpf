using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetAdditionalExpenseRp : BaseListRp {

        [DataMember]
        public List<GetAdditionalExpenseResult> wLst { get; set; }
    }
}