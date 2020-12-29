using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing
{
    public class GetReturnMCommSetUsrRp : BaseListRp
    {
        [DataMember]
        public List<GetReturnMCommSetUsrResult> wLst { get; set; }
    }
}