using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetPenaltyCentreRt : BaseListRt {

        [DataMember]
        public List<GetIOUPenalty_ByRowIDResult> pData { get; set; }

        [DataMember]
        public List<GetIOUPenaltyDailyDtlResult> pDataDtl { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public long pAuthBy { get; set; }

    }
}