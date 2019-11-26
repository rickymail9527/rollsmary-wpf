using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetCalcChipTranInterestRp : BaseListRp {
        [DataMember]
        public List<CalcChipTranInterestResult> wLst { get; set; }
    }
}