using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetEasyBetGameHistBySessionIDRp : BaseListRp {
        [DataMember]
        public List<GetEasyBetGameHistBySessionIDResult> wLst { get; set; }
    }
}