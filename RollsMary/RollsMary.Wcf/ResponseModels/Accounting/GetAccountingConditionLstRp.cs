using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingConditionLstRp : BaseListRp {
        [DataMember]
        public List<GetAccountingConditionLstResult> wLst { get; set; }
    }
}