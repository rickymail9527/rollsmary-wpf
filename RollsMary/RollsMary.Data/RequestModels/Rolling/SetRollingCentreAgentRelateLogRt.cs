using RollsMary.Data.DataContext.RollingContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingCentreAgentRelateLogRt : BaseRt {

        [DataMember]
        public List<GetRollingCentreAgentRelateLogResult> pData { get; set; }

    }

}