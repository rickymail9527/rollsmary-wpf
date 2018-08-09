using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetAccountingMiscLstByGrpRp : BaseListRp {
        [DataMember]
        public List<GetAccountingMiscLstByGrpResult> wLst { get; set; }
    }
}