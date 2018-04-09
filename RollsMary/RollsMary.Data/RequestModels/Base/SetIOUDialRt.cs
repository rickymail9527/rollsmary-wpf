
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SetIOUDialRt : BaseRt {

        [DataMember]
        public List<GetIOUDialResult> pHdrData { get; set; }

        [DataMember]
        public List<GetIOUDialDtlResult> pDtlData { get; set; }

        [DataMember]
        public Guid pFlowGuid { get; set; }


    }
}