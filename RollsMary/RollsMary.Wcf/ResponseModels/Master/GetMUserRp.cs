using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    public class GetMUserRp : BaseListRp {

        [DataMember]
        public List<GetMUserResult> wLst { get; set; }
    }
}