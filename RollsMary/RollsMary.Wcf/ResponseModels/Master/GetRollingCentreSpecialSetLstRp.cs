using RollsMary.Data.DataContext.SUNERP.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetRollingCentreSpecialSetLstRp : BaseListRp {
        [DataMember]
        public List<GetRollingCentreSpecialSetListResult> wLst { get; set; }

    }
}