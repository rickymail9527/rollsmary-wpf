using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class GetRollingTranRp : BaseListRp {

        [DataMember]
        public List<GetCounterRollingRollTranResult> wLst { get; set; }
    }
}