using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class SetAccountingIncomeRp : BaseListRp {
        [DataMember]
        public List<SetAccountingIncomeResult> wLst { get; set; }
    }
}