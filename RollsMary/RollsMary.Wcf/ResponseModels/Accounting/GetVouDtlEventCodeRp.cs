using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetVouDtlEventCodeRp : BaseRp {
        [DataMember]
        public List<GetVouDtlEventCodeResult> wLst { get; set; }
    }
}