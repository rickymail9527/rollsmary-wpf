using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetTicketCollectionPointRp : BaseRp {
        [DataMember]
        public List<GetTicketCollectionPoint_ShareResult> wLst { get; set; }
    }
}