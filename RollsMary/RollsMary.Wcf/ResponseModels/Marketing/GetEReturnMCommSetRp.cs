using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing
{
    public class GetEReturnMCommSetRp : BaseListRp
    {
        [DataMember]
        public List<GetReturnMCommSetResult> wLst { get; set; }
    }
}