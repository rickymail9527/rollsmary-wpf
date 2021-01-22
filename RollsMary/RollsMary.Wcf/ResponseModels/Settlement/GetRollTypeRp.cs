using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetRollTypeRp : BaseListRp {
        [DataMember]
        public List<GetRollTypeResult> wLst { get; set; }
    }
}