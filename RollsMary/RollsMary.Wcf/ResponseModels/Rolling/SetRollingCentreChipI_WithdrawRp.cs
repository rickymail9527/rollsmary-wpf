
using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetRollingCentreChipI_WithdrawRp : BaseListRp {

        [DataMember]
        public List<SetRollingCentreChipI_WithdrawResult> wLst { get; set; }

        [DataMember]
        public string wGUID { get; set; }

    }
}