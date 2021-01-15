using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetAgentAuthByCodeInRp :BaseListRp{
        [DataMember]
        public List<GetAgentAuthByCodeInResult> wLst { get; set; }
    }
}