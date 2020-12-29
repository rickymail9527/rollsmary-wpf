using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetCompExpShare_ByRowIDRp : BaseRp {
        [DataMember]
        public GetCompExpShare_ByRowIDResult wLst { get; set; }
    }
}