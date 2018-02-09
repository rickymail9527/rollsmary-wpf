using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetUserRp : BaseListRp {
        [DataMember]
        public List<GetUsrResult> wLst { get; set; }
    }
}