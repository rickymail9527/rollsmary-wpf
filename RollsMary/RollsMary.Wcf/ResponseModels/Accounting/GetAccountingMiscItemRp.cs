using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingMiscItemRp : BaseListRp {
        [DataMember]
        public List<GetAccountingMiscItemResult> wLst { get; set; }
    }
}