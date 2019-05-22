using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetRoleTargetDtlRp : BaseListRp {
        [DataMember]
        public List<GetRoleTargetDtlResult> wLst { get; set; }
    }
}