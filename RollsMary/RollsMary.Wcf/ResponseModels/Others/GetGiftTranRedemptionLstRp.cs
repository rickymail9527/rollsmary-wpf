using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetGiftTranRedemptionLstRp : BaseListRp {
        [DataMember]
        public List<GetGiftTranRedemptionLstResult> wLst { get; set; }
    }
}