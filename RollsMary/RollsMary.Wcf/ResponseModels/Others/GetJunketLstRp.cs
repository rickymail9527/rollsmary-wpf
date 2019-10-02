using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetJunketLstRp : BaseListRp {
        [DataMember]
        public List<GetJunketLstResult> wLst { get; set; }
    }
}