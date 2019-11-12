using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingIncomeLstRp : BaseListRp {
        [DataMember]
        public List<GetAccountingIncomeLstResult> wLst { get; set; }
    }
}