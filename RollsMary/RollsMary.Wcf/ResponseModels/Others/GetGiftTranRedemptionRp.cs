using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetGiftTranRedemptionRp : BaseListRp {
        [DataMember]
        public List<GetGiftTranRedemptionResult> wLst { get; set; }
    }
}