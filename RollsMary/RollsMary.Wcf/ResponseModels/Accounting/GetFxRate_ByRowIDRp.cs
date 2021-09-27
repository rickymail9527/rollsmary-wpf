using RollsMary.Data.DataContext.AccountingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetFxRate_ByRowIDRp:BaseRp {
        [DataMember]
        public GetFxRate_ByRowIDResult wLst { get; set; }
    }
}