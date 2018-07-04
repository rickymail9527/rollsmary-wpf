using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetCashTransferRp : BaseRp {
        [DataMember]
        public List<GetCashTransferResult> wLst { get; set; }
    }
}