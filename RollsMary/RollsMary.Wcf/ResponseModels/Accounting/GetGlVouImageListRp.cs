using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetGlVouImageListRp : BaseRp {
        [DataMember]
        public List<GetGlVouImageListResult> wLst { get; set; }
    }
}