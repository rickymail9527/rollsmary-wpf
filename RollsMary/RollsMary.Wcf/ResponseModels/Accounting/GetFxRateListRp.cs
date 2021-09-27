using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetFxRateListRp : BaseListRp {
        [DataMember]
        public List<GetFxRateListResult> wLst { get; set; }
    }
}