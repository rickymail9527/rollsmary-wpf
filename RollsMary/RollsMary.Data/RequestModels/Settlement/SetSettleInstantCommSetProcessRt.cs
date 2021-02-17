using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    public class SetSettleInstantCommSetProcessRt : BaseRt {

        [DataMember]
        public List<GetSettleInstantCommSetLstResult> pData { get; set; }
    }
}
