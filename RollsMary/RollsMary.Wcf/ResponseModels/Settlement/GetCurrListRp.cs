using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetCurrListRp : BaseListRp{
        [DataMember]
        public List<GetCurrListResult> wLst { get; set; }
    }
}