using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetServiceCounterGPSLstRp : BaseListRp {
        [DataMember]
        public List<GetServiceCounterGPSLstResult> wLst { get; set; }

    }
}