using RollsMary.Data.DataContext.AccountingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
   public class SetFxRateRt : BaseRt {
        [DataMember]
        public List<GetFxRate_ByRowIDResult> pData { get; set; }
    }
}
