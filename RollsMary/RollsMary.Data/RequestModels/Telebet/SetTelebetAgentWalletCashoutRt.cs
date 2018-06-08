using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetAgentWalletCashoutRt : BaseRt {


        [DataMember]
        public List<GetTelebetAgentWalletTranByRowIDResult> pData { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public long pAuthBy { get; set; }

        [DataMember]
        public char? pTryRun { get; set; }



    }
}
