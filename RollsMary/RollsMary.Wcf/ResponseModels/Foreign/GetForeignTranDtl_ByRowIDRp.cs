using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {
    [DataContract]
    public class GetForeignTranDtl_ByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetForeignTranDtl_ByRowIDResult> wLst { get; set; }
    }
}