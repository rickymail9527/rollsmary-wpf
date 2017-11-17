using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    public class GetMDTeamContactRp : BaseListRp {
        [DataMember]
        public List<GetMDTeamContactResult> wLst { get; set; }
    }
}