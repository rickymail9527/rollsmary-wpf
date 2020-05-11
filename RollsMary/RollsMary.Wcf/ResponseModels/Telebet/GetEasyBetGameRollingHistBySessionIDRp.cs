using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetEasyBetGameRollingHistBySessionIDRp : BaseListRp {
        [DataMember]
        public List<GetEasyBetGameRollingHistBySessionIDResult> wLst { get; set; }
    }
}