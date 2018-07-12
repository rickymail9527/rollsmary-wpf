using RollsMary.Data.DataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class SetAccountingMiscRt : BaseRt {
        [DataMember]
        public List<GetAccountingMiscResult> pLst { get; set; }
    }
}
