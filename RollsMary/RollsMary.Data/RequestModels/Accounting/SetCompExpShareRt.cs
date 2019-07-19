using RollsMary.Data.DataContext.AccountingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class SetCompExpShareRt : BaseRt {
        [DataMember]
        public List<GetCompExpShare_ByRowIDResult> pData { get; set; }
    }
}
