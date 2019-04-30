using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    public class GetAirportListForShareRp : BaseListRp {
        [DataMember]
        public List<GetAirportListForShareResult> wLst { get; set; }
    }
}