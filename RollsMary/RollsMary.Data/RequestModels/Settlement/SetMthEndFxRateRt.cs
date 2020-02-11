using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetMthEndFxRateRt : BaseRt {

        [DataMember]
        public List<GetMthEndFxRateResult> pData { get; set; }

        [DataMember]
        public string pSettlePeriod { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}