using System.Collections.Generic;
using System.Runtime.Serialization;
using CRM.Data.DataContext.BookingDataContext;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetProcessCashTransferRefundRp : BaseRp {
        [DataMember]
        public List<SetProcessCashTransferRefundResult> wLst { get; set; }
    }
}