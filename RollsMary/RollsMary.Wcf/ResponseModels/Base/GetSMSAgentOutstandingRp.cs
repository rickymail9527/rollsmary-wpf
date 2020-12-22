using RollsMary.Data.DataContext.SUNERP.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetSMSAgentOutstandingRp : BaseListRp {

        [DataMember]
        public List<GetSMSAgentOutstandingResult> wLst { get; set; }
    }
}