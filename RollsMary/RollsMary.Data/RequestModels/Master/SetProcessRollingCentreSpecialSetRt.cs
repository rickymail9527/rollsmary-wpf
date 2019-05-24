using RollsMary.Data.DataContext.SUNERP.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class SetProcessRollingCentreSpecialSetRt : BaseListRt {
        [DataMember]
        public List<GetRollingCentreSpecialSetListResult> pData { get; set; }

    }
}
