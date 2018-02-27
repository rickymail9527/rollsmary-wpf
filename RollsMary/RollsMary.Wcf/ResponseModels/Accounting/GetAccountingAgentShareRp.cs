using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingAgentShareRp : BaseListRp {
        [DataMember]
        public List<GetAccountingAgentShareResult> wLst { get; set; }
    }
}