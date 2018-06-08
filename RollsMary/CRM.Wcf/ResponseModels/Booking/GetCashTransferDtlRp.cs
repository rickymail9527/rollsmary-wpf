using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetCashTransferDtlRp : BaseListRp {
        [DataMember]
        public List<GetCashTransferDtlResult> wLst { get; set; }
    }
}