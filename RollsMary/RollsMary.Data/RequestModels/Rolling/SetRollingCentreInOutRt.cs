using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.RollingContext;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingCentreInOutRt : BaseRt {

        [DataMember]
        public List<GetRollingCentreInOutResult> pData { get; set; }

    }
}