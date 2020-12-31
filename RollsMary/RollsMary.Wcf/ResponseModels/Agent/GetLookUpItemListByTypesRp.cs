using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetLookUpItemListByTypesRp : BaseListRp {
        [DataMember]
        public Dictionary<string, List<GetLookUpItemListByTypesResult>> wResult { get; set; }
    }
}