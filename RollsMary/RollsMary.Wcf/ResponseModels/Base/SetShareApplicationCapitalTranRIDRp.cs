using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {
    public class SetShareApplicationCapitalTranRIDRp : BaseListRp {
        [DataMember]
        public List<SetShareApplicationCapitalTranRIDResult> wLst { get; set; }
    }
}