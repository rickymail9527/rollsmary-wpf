using RollsMary.Share.Models.Operate;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetIdentifyFaceRp : BaseListRp {
        [DataMember]
        public List<OpIdentifyFaceCustModel> wLst { get; set; }
    }
}