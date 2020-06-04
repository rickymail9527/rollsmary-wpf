using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetCashTransferRefund_RefNoRp : BaseRp {
        [DataMember]
        public List<GetCashTransferRefund_RefNoResult> wLst { get; set; }
    }
}