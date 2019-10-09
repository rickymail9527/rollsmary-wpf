using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetIOUPenalyteSetRt : BaseListRt {

        [DataMember]
        public List<GetIOUPenaltySetListResult> pDataLst { get; set; }
    }
}