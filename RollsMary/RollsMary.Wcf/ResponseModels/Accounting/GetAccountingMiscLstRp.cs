using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingMiscLstRp : BaseListRp {
        [DataMember]
        public List<GetAccountingMiscLstResult> wLst { get; set; }
    }
}