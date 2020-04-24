using System.Runtime.Serialization;
using System.Collections.Generic;
using System;
using System.IO;
using RollsMary.Share.Models;
using RollsMary.Data.DataContext.UpdateClientContext;

namespace RollsMary.Wcf.ResponseModels.UpdateClient {

    [DataContract]
    public class GetEndPointByCageCodeInRp : BaseListRp {

        [DataMember]
        public List<GetEndPointByCageCodeInResult> wLst { get; set; }
    }
}