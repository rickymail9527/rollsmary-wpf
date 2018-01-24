using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetGiftTran_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetGiftTran_ByAgentCodeInResult> wLst { get; set; }
    }
}