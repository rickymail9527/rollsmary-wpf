using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetVouDtlListRp : BaseListRp {
        [DataMember]
        public List<GetVouDtlListResult> wLst { get; set; }
    }
}