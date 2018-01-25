using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    public class GetCustExternalRollLogRp : BaseListRp {
        [DataMember]
        public List<GetCustExternalRollLogResult> wLst { get; set; }
    }
}