using RollsMary.Data.DataContext.AccountingContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetCompExpGrpRp : BaseRp {
        [DataMember]
        public List<GetCompExpGrpResult> wLst { get; set; }
    }
}