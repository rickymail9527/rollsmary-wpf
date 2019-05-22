using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetRollingCentreExchangeLogRt : BaseListRt {
        [DataMember]
        public string pGuid { get; set; }

    }
}
