using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetProcessIOUPenaltyRt : BaseListRt {

        [DataMember]
        public List<GetIOUPenalty_ByRowIDResult> pData { get; set; }

        [DataMember]
        public List<GetIOUPenaltyDailyDtlResult> pDataDtl { get; set; }
    }
}