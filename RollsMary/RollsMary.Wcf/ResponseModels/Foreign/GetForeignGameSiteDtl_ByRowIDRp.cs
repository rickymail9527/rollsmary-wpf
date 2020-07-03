using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {
    [DataContract]
    public class GetForeignGameSiteDtl_ByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetForeignGameSiteDtl_ByRowIDResult> wLst { get; set; }
    }
}