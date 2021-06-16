using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetAgentFollowInfoByDateRt : BaseListRt {

        [DataMember]
        public List<GetAgentFollowByIsCommResult> pData { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

    }
}
