using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetVouPrefixListRp : BaseListRp {
        [DataMember]
        public List<GetVouPrefixListResult> wLst { get; set; }
    }
}