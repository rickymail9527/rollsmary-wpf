using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetCashTransferLstRp : BaseListRp {
        [DataMember]
        public List<GetCashTransferLstResult> wLst { get; set; }
    }
}