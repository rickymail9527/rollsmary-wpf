using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class SetTelebetAgentWalletCashoutRp : SetBaseRp {

        [DataMember]
        public List<SetTelebetAgentWalletCashoutResult> wLst { get; set; }

        [DataMember]
        public string wGUID { get; set; }

    }
}