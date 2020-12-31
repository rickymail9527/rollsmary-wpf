using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling
{
    public class GetRollingCenterPitLstRp : BaseListRp
    {
        [DataMember]
        public List<GetRollingCenterPitLstResult> wLst { get; set; }
    }
}