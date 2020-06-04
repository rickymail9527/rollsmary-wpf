using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetCashTransferRefundLstRp : BaseRp {
        [DataMember]
        public List<GetCashTransferRefundLstResult> wLst { get; set; }
    }
}