using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetChipTranForInterestRp : BaseListRp {
        [DataMember]
        public List<GetChipTranForInterestResult> wLst { get; set; }
    }
}