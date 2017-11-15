using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class GetBPlaySettleItemSetRp : BaseListRp {
        [DataMember]
        public List<GetBPlaySettleItemSetResult> wLst { get; set; }
    }
}