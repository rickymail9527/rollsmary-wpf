using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetProcessTelebetAgentWalletTranRt : BaseListRt {
        [DataMember]
        public List<GetTelebetAgentWalletTranByRowIDResult> pData { get; set; }


    }
}
