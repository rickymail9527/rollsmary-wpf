using RollsMary.Data.DataContext.SUNERP.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetExcludeUserRp : BaseListRp {

        [DataMember]
        public List<GetExcludeUserResult> wLst { get; set; }
    }
}