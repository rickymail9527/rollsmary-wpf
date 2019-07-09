using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetWalletTranListRp : BaseListRp {
        [DataMember]
        public List<GetTelebetWalletTranListResult> wLst { get; set; }
    }
}