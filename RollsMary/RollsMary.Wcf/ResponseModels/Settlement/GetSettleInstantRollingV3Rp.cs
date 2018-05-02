using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {

    [DataContract]
    public class GetSettleInstantRollingV3Rp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantRollingV3Result> wLst { get; set; }
    }
}