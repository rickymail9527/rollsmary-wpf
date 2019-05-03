using RollsMary.Data.DataContext.AccountingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class SetGlDeptRt : BaseRt {
        [DataMember]
        public List<GetGlDept_ByRowIDResult> pGlDeptData { get; set; }
    }
}
