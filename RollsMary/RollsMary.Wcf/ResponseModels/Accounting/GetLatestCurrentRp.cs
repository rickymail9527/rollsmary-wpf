using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetLatestCurrentRp : BaseListRp {
        [DataMember]
        public List<GetLatestCurrentResult> wLst { get; set; }
    }
}