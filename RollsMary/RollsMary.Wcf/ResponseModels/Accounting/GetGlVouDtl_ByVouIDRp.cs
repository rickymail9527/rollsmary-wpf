using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetGlVouDtl_ByVouIDRp : BaseListRp {
        [DataMember]
        public List<GetGlVouDtl_ByVouIDResult> wLst { get; set; }
    }
}