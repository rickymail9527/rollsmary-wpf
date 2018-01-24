using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SeteVoucherRp : BaseListRp {
        [DataMember]
        public List<SeteVoucherResult> wLst { get; set; }
    }
}