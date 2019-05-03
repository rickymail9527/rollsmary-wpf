using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {

    [DataContract]
    public class GetBFTranRtn_ByBFRIDRp : BaseListRp {

        [DataMember]
        public List<GetBFTranRtn_ByBFRIDResult> mLst { get; set; }
    }
}