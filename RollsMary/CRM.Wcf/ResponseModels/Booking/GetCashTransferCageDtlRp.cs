using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetCashTransferCageDtlRp : BaseRp {
        [DataMember]
        public List<GetCashTransferCageDtlResult> wLst { get; set; }
    }
}