using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {
    [DataContract]
    public class GetForeignGameSiteDtl_ByGameSiteRowIDRp : BaseListRp {
        [DataMember]
        public List<GetForeignGameSiteDtl_ByGameSiteRowIDResult> wLst { get; set; }
    }
}