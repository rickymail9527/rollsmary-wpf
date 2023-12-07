
using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAgentCardRp : BaseListRp {
        [DataMember]
        public List<GetAgentCardResult> wLst { get; set; }
    }
}