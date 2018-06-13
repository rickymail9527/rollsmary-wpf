using FaceProcess.Share.Models;
using RollsMary.Share.Models.Operate;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetDetectFaceRp : BaseListRp {
        [DataMember]
        public List<OpFaceModel> wLst { get; set; }
    }
}