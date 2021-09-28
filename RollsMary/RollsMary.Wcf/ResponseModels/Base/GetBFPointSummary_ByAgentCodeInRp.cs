using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetBFPointSummary_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetBFPointSummary_ByAgentCodeInResult> wLst { get; set; }
    }
}