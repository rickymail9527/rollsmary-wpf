using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetSettleTranRt : BaseRt {

        [DataMember]
        public List<GetSettleTranResult> pData { get; set; }
    }
}