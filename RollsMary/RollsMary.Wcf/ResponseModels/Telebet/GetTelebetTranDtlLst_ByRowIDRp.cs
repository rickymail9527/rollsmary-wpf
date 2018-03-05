using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranDtlLst_ByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranDtlLst_ByRowIDResult> wLst { get; set; }
    }
}