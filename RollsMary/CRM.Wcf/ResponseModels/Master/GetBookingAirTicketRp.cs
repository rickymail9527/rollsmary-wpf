using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetBookingAirTicketRp : BaseListRp {
        [DataMember]
        public List<GetBookingAirTicket_MasterResult> wLst { get; set; }
    }
}