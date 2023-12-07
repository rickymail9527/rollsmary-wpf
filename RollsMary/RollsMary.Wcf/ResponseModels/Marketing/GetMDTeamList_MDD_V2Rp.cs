using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMDTeamList_MDD_V2Rp : BaseListRp {
        [DataMember]
        public List<GetMDTeamList_MDD_V2Result> wLst;
    }
}