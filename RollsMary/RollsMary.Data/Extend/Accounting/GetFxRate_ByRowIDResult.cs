using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AccountingContext {
    public partial class GetFxRate_ByRowIDResult {
        [DataMember]
        public string wCurrDesc { get; set; }
    }
}
