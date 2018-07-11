using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetServiceCounterGPSRp : BaseListRp {
        [DataMember]
        public List<SetServiceCounterGPSResult> wLst { get; set; }
    }
}