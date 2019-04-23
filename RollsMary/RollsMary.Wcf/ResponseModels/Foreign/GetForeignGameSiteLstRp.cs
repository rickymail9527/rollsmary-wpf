using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {
    [DataContract]
    public class GetForeignGameSiteLstRp : BaseListRp {
        [DataMember]
        public List<GetForeignGameSiteLstResult> wLst { get; set; }
    }
}