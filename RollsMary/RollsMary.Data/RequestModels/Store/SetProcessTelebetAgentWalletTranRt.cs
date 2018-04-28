using RollsMary.Data.DataContext.StoreContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class SetProcessTelebetAgentWalletTranRt : BaseRt {

        [DataMember]
        public List<GetTelebetAgentWalletTranByRowIDResult> pData { get; set; }

        [DataMember]
        public string pFunctionCD { get; set; }


        [DataMember]
        public string pIsEastBetNewFlow { get; set; }
    }
}