using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetTelebetRollingRequestRp : BaseListRp {
        [DataMember]
        public List<GetTelebetRollingRequestResult> wLst { get; set; }

    }
}