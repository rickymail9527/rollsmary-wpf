using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class SetRoleTargetSetRp : BaseListRp {
        [DataMember]
        public List<SetRoleTargetSetResult> wResult { get; set; }
    }
}