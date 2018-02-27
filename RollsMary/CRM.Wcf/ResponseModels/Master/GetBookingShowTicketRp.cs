using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetBookingShowTicketRp : BaseListRp {
        [DataMember]
        public List<GetBookingShowTicket_MasterResult> wLst { get; set; }
    }
}