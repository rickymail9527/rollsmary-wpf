using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetVouListRp : BaseListRp {
        [DataMember]
        public List<GetVouListResult> wLst { get; set; }
    }
}