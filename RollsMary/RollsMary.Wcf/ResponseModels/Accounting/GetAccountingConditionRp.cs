using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingConditionRp : BaseListRp {
        [DataMember]
        public List<GetAccountingConditionResult> wLst { get; set; }
    }
}