using RollsMary.Data.DataContext.AccountingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetCOAOptionsRp :BaseListRp {
        [DataMember]
        public List<GetCOAOptionsResult> wLst { get; set; }
    }
}