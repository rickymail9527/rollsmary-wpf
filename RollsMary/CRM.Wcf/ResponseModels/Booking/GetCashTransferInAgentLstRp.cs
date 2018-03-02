using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetCashTransferInAgentLstRp : BaseListRp {
        [DataMember]
        public List<GetCashTransferInAgentLstResult> wLst { get; set; }
    }
}