using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetAgentAuthList_ByAgentCodeInForPassengerRp : BaseListRp {
        [DataMember]
        public List<GetAgentAuthList_ByAgentCodeInForPassenger_MasterResult> wLst { get; set; }
    }
}