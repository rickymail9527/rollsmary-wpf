using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingIncomeItemRp : BaseListRp {
        [DataMember]
        public List<GetAccountingIncomeItemResult> wLst { get; set; }
    }
}