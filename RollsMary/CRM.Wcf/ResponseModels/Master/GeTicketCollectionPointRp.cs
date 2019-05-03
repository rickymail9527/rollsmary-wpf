using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetTicketCollectionPointRp : BaseListRp {

        [DataMember]
        public List<GetTicketCollectionPoint_MasterResult> wLst { get; set; }
    }
}