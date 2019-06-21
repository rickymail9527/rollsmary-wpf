using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetTeamListByUsrIdRp : BaseListRp {
        [DataMember]
        public List<GetTeamListByUsrIdResult> wLst { get; set; }
    }
}