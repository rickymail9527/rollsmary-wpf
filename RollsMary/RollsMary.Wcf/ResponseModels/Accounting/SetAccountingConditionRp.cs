using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class SetAccountingConditionRp : BaseListRp {
        [DataMember]
        public List<SetAccountingConditionResult> wLst { get; set; }
    }
}