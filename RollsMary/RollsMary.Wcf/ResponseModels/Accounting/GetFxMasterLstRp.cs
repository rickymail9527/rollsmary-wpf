using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetFxMasterLstRp : BaseListRp {
        [DataMember]
        public List<GetFxMasterLstResult> wLst { get; set; }
    }
}