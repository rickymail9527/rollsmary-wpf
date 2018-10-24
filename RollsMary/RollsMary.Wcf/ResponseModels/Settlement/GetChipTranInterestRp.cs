using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetChipTranInterestRp : BaseListRp {
        [DataMember]
        public List<GetChipTranInterestResult> wLst { get; set; }
    }
}