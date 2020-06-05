using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class SetGroupMarkerSettleRt : BaseRt {
        [DataMember]
        public List<GetGroupMarkerSettleResult> pData { get; set; }

        [DataMember]
        public string pRtnTable { get; set; }
    }
}
