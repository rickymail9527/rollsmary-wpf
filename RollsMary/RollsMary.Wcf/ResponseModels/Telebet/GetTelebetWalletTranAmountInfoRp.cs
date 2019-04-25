using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetWalletTranAmountInfoRp : BaseListRp {
        [DataMember]
        public List<GetTelebetWalletTranAmountInfoResult> wLst { get; set; }
    }
}