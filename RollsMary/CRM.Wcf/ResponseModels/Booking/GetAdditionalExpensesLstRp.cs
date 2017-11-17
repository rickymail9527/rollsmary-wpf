using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAdditionalExpenseLstRp : BaseListRp {
        [DataMember]
        public List<GetAdditionalExpenseLstResult> wLst { get; set; }
    }
}