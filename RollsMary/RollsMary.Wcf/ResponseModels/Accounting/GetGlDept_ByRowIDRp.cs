using RollsMary.Data.DataContext.AccountingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetGlDept_ByRowIDRp :BaseRp{
        [DataMember]
        public GetGlDept_ByRowIDResult wLst { get; set; }
    }
}