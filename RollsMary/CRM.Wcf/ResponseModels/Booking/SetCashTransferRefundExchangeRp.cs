using System.Collections.Generic;
using System.Runtime.Serialization;
using CRM.Data.DataContext.BookingDataContext;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetCashTransferRefundExchangeRp : BaseRp {
        [DataMember]
        public List<SetCashTransferRefundExchangeResult> wLst { get; set; }
    }
}