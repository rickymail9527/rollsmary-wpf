using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetSysPeriodListRp : BaseListRp {
        [DataMember]
        public List<GetSysPeriodListResult> wLst { get; set; }
    }
}