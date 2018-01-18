using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetRouteTicketRp : BaseListRp
    {

        [DataMember]
        public List<SetRouteTicketResult> wLst { get; set; }
    }
}