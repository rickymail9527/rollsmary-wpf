using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetRoleTargetLst_ByHeaderRp : BaseListRp {
        [DataMember]
        public List<GetRoleTargetLst_ByHeaderResult> wLst { get; set; }
    }
}