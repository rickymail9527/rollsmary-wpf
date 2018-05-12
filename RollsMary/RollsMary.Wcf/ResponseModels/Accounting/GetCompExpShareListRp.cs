using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetCompExpShareListRp : BaseListRp {
        [DataMember]
        public List<GetCompExpShareListResult> wLst { get; set; }
    }
}