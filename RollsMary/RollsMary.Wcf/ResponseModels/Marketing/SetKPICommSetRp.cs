using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing
{
    public class SetKPICommSetRp : BaseListRp
    {
        [DataMember]
        public List<SetKPICommSetResult> wLst { get; set; }
    }
}