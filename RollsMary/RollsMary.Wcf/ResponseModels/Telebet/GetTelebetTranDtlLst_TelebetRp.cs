using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranDtlLst_TelebetRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranDtlLst_TelebetResult> wLst { get; set; }
    }
}