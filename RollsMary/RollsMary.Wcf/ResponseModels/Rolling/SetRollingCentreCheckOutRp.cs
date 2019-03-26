
using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetRollingCentreExchangeRp : BaseListRp {

        [DataMember]
        public List<SetRollingCentreExchangeResult> wLst { get; set; }

        [DataMember]
        public string wGUID { get; set; }

    }
}