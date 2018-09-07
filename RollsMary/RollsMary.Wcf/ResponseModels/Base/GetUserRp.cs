using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetUserRp : BaseListRp {
        [DataMember]
        public List<GetUsrResult> wLst { get; set; }
    }
}