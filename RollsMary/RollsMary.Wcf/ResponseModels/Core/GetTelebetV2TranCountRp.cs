using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetTelebetV2TranCountRp : BaseRp {

        [DataMember]
        public List<GetTelebetV2TranCountResult> wLst { get; set; }
    }
}