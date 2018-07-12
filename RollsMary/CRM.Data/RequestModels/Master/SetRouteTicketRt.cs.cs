using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetRouteTicketRt : BaseListRt
    {


        [DataMember]
        public List<SetRouteTicketResult> pLst { get; set; }
    }
}
