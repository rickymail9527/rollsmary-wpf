using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetTelebetWalletTranByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetWalletTranByRowIDResult> wLst { get; set; }
    }
}