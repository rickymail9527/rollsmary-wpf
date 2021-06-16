using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {
    [DataContract]
    public class GetForeignGameSiteListRp :BaseListRp {
        [DataMember]
        public List<GetForeignGameSiteListResult> wLst { get; set; }
    }
}