using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetRollingV2Rp : BaseListRp {

        [DataMember]
        public List<SetRollingV2Result> wLst { get; set; }

    }
}