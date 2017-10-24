using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetVoucherRp : BaseListRp {

        [DataMember]
        public List<GetVoucher_BookingResult> wLst { get; set; }
    }
}