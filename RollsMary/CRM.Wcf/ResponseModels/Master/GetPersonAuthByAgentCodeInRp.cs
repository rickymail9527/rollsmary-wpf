using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetPersonAuthByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetPersonAuthByAgentCodeInResult> wLst { get; set; }
    }
}