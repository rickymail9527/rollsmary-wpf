using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetWalletTranByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetWalletTranByRowIDResult> wLst { get; set; }
    }
}