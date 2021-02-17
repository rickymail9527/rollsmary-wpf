using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class SetTelebetWalletCashoutRp : SetBaseRp {
        [DataMember]
        public List<SetTelebetWalletCashoutResult> wLst { get; set; }

        [DataMember]
        public string wUUID { get; set; }
    }
}