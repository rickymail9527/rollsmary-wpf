using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetCashTransferRp : BaseListRp {
        [DataMember]
        public List<SetCashTransferResult> wLst { get; set; }
    }
}