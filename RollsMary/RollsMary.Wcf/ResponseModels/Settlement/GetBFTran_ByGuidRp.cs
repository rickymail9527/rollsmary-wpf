using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {

    [DataContract]
    public class GetBFTran_ByGuidRp : BaseListRp {
        [DataMember]
        public List<GetBFTran_ByGuidResult> wLst { get; set; }
    }
}