using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetProcessMDAgentFollowMovementRt : BaseListRt {
        [DataMember]
        public List<GetMDAgentFollowMovement_ByRowIDResult> pLst { get; set; }

    }
}
