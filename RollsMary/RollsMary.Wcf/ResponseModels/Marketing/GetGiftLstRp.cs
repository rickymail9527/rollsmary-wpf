using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetGiftLstRp : BaseListRp {
        [DataMember]
        public List<GetGiftLstResult> wLst { get; set; }
    }
}