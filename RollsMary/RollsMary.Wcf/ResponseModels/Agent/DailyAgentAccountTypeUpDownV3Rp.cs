using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class DailyAgentAccountTypeUpDownV3Rp : BaseListRp {

        [DataMember]
        public List<DailyAgentAccountTypeUpDownV3Result> wLst { get; set; }
    }
}