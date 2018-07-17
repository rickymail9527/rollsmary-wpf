using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing
{
    public class SetKPIRoleCommSetRp : BaseListRp
    {
        [DataMember]
        public List<SetKPIRoleCommSetResult> wLst { get; set; }
    }
}