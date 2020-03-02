
using FaceProcess.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetOperateTranCustFaceRt : Share.Models.BaseRt {
        [DataMember]
        public List<DetectFaceModel> pDetectFaceModelLst { get; set; }

        [DataMember]
        public string pRefNo { get; set; }
        [DataMember]
        public long? pOperateTranDtlRID { get; set; }

    }
}
