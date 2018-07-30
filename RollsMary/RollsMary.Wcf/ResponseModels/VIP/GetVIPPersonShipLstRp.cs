using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetVIPPersonShipLstRp : BaseRp {
        [DataMember]
        public List<GetVIPPersonShipLstResult> wLst { get; set; }
    }
}