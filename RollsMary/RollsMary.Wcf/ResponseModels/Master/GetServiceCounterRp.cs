using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetServiceCounterRp : BaseListRp {
        [DataMember]
        public List<GetServiceCounterResult> wLst { get; set; }
    }
}