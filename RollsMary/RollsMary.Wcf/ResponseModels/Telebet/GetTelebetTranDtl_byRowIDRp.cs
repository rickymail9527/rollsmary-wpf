using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranDtl_ByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranDtl_ByRowIDResult> wLst { get; set; }
    }
}