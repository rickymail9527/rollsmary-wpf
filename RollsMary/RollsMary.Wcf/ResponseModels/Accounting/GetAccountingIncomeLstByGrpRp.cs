using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingIncomeLstByGrpRp : BaseListRp {
        [DataMember]
        public List<GetAccountingIncomeLstByGrpResult> wLst { get; set; }
    }
}