using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAdditionalExpensesByRowIdRp : BaseListRp {

        [DataMember]
        public List<GetAdditionalExpensesByRowIdResult> wLst { get; set; }
    }
}