using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetIISLstRp : BaseListRp {
        [DataMember]
        public List<GetIISLstResult> wLst { get; set; }
    }
}