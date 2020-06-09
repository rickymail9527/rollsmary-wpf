using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetPersonByAgentCodeInRp : BaseRp {
        [DataMember]
        public List<GetPersonByAgentCodeInResult> wLst { get; set; }
    }
}