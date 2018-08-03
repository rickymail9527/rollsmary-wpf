using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetCashTransferInAgentLstRp : BaseRp {
        [DataMember]
        public List<GetCashTransferInAgentLstResult> wLst { get; set; }
    }
}