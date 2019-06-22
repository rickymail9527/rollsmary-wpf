using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetMDCreditAgentInfoRp : BaseListRp {
        [DataMember]
        public List<GetMDCreditAgentInfoResult> wLst { get; set; }
    }
}