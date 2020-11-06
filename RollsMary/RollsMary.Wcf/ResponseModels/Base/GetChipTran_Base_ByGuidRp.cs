using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetChipTran_Base_ByGuidRp : BaseRp {
        [DataMember]
        public decimal wSumCashChip { get; set; }

        [DataMember]
        public decimal wGrpTotAmt_Cash { get; set; }

        [DataMember]
        public decimal wLocGrpTotAmt_Cash { get; set; }
    }
}