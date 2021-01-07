using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetProcessTelebetWalletTranRt : BaseListRt {
        [DataMember]
        public List<GetTelebetWalletTranByRowIDResult> pData { get; set; }
    }
}
