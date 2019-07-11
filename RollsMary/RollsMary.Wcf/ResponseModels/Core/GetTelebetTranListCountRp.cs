using RollsMary.Data.DataContext.SUNERP.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetTelebetTranListCountRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranListCountResult> wLst { get; set; }
    }
}