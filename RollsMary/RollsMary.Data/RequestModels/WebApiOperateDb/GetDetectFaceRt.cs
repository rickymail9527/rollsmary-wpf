
using FaceProcess.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class GetDetectFaceRt : Share.Models.BaseRt {
        [DataMember]
        public DetectFaceModel pDetectFaceModel { get; set; }

        [DataMember]
        public string pRefNo { get; set; }
    }
}
