using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Settlement {

    [DataContract]
    public class SetSettleInstantV3_ByTranNoRp : BaseListRp {
        [DataMember]
        public List<SetSettleInstantV3_ByTranNoResult> wLst { get; set; }
    }
}