using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentRollRankRp : BaseListRp {

        [DataMember]
        public List<GetAgentRollRankResult> wLst { get; set; }
    }
}