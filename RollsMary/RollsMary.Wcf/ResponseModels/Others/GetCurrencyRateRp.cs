using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetCurrencyRateRp : BaseListRp {
        [DataMember]
        public List<GetCurrencyRateResult> wLst { get; set; }
    }
}