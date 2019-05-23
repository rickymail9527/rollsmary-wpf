using RollsMary.Data.DataContext.AccountingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class SetGlVouImageRt : BaseRt {
        [DataMember]
        public List<GetGlVouImageListResult> wLst { get; set; }
    }
}
