using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionCashTransferRp : BaseRp {
        [DataMember]
        public List<ActionCashTransferResult> wLst { get; set; }
        [DataMember]
        public long wCashTransferRid { get; set; }
    }
}