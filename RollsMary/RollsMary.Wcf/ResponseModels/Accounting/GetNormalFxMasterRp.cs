using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetNormalFxMasterRp : BaseListRp {
        [DataMember]
        public List<GetNormalFxMasterResult> wLst { get; set; }
    }
}