using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetProcessMDAgentFollowMovementDtlRt : BaseListRt {
        [DataMember]
        public List<GetMDAgentFollowMovement_ByRowIDResult> pMainLst { get; set; }
        [DataMember]
        public List<GetMDAgentFollowMovementDtlResult> pLst { get; set; }
        [DataMember]
        public long pAgentFollowMovementRid { get; set; }

    }
}
