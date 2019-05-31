using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranDtlRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranDtlResult> wLst { get; set; }
    }
}