using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class SetProcessTelebetAgentWalletTranRt : BaseListRt {

        [DataMember]
        public List<GetTelebetAgentWalletTranByRowIDResult> pData { get; set; }

        [DataMember]
        public string pNonceToken { get; set; }
    }
}
