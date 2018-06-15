using RollsMary.Data.DataContext.AccountingContext;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Accounting {
    [DataContract]
    public class GetGlVou_ByRowIDRp : BaseRp {
        [DataMember]
        public GetGlVou_ByRowIDResult wLst { get; set; }
    }
}