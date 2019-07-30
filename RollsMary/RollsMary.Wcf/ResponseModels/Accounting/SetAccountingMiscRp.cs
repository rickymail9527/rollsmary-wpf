using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class SetAccountingMiscRp : BaseListRp {
        [DataMember]
        public List<SetAccountingMiscResult> wLst { get; set; }
    }
}