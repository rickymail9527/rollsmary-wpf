using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetCashTransferRt : BaseListRt {
        [DataMember]
        public List<SetCashTransferResult> pLst { get; set; }
    }
}
