using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingIncomeRp : BaseListRp {
        [DataMember]
        public List<GetAccountingIncomeResult> wLst { get; set; }
    }
}