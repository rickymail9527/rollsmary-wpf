using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetRollingApplicationAgent_ByAPPRIDRp : BaseListRp{
        [DataMember]
        public List<GetRollingApplicationAgent_ByAPPRIDResult> wLst { get; set; }
    }
}