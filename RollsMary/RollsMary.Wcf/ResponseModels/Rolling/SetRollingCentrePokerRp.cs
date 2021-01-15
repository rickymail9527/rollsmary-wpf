using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetRollingCentrePokerRp : BaseListRp {

        [DataMember]
        public List<SetRollingCentrePokerResult> wLst { get; set; }

        [DataMember]
        public string wGUID { get; set; }

    }
}