using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing
{
    public class GetKPICommSetRp : BaseListRp
    {
        [DataMember]
        public List<GetKPICommSetResult> wLst { get; set; }
    }
}