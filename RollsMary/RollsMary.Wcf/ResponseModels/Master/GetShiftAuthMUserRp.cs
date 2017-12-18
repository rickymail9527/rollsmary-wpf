using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    public class GetShiftAuthMUserRp : BaseListRp {

        [DataMember]
        public List<GetShiftAuthMUserResult> wLst { get; set; }
    }
}