using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {

    [DataContract]
    public class GetBFTranRp : BaseListRp {

        [DataMember]
        public List<GetBFTranResult> mLst { get; set; }
    }
}