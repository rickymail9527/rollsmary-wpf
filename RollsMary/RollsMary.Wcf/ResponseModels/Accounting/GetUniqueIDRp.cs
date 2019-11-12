using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetUniqueIDRp : BaseListRp {
        [DataMember]
        public List<GetUniqueIDResult> wLst { get; set; }
    }
}