
using RollsMary.Data.DataContext.MarketingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetUsr_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetUsr_ByRowIDResult wLst { get; set; }
    }
}