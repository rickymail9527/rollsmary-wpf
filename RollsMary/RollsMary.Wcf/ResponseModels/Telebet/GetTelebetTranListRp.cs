using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranListRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranListResult> wLst { get; set; }
    }
}