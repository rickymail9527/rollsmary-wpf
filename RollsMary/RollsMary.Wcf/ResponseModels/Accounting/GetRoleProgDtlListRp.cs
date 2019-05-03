using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetRoleProgDtlListRp:BaseListRp {
        [DataMember]
        public List<GetRoleProgDtlListResult> wLst { get; set; }
    }
}