using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetRouteLstRp : BaseRp {
        [DataMember]
        public List<GetRouteLstResult> wLst { get; set; }
    }
}