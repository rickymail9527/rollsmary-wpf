using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetGlDeptListRp : BaseListRp {
        [DataMember]
        public List<GetGlDeptListResult> wLst { get; set; }
    }
}