using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerAgentRollManagementLstRp : BaseListRp {
        [DataMember]
        public List<GetPokerAgentRollManagementLstResult> wLst { get; set; }
    }
}
