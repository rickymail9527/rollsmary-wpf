using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingMiscRp : BaseListRp {
        [DataMember]
        public List<GetAccountingMiscResult> wLst { get; set; }
    }
}