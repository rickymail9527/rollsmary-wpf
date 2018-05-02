using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetTeamMemberList_MDDRp : BaseListRp {
        [DataMember]
        public List<GetTeamMemberList_MDDResult> wLst { get; set; }
    }
}