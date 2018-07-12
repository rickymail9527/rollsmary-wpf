using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetShowTicketPriceByShowIDRp : BaseListRp {

        [DataMember]
        public List<GetShowTicketPriceByShowIDResult> wLst { get; set; }
    }
}