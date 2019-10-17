using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class DailyAgentAccountTypeUpDownV4Rp : BaseListRp {

        [DataMember]
        public List<DailyAgentAccountTypeUpDownV4Result> wLst { get; set; }
    }
}