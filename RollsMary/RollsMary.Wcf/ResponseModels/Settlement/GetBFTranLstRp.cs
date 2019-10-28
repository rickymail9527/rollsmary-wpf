using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {

    [DataContract]
    public class GetBFTranLstRp : BaseListRp {
        [DataMember]
        public List<GetBFTranLstResult> wLst { get; set; }
    }
}