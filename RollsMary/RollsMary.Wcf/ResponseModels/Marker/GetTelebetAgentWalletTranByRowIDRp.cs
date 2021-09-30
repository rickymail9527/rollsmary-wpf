using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetTelebetAgentWalletTranByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetAgentWalletTranByRowIDResult> wLst { get; set; }
    }
}