using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetSettleTranAdminModeRp : BaseRp {

        [DataMember]
        public List<SetSettleTranAdminModeResult> wLst { get; set; }
    }
}