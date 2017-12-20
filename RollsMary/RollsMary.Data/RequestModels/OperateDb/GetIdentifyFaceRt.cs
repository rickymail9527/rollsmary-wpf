using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetIdentifyFaceRt : Share.Models.BaseRt {
        [DataMember]
        public string pFaceId { get; set; }
        [DataMember]
        public byte[] pImageArray { get; set; }
        [DataMember]
        public int pImage_width { get; set; }
        [DataMember]
        public int pImage_height { get; set; }
        [DataMember]
        public int pMax_image_size { get; set; }
        [DataMember]
        public long? pCustRID { get; set; } //20171219 Task #41337 (Story #41334) OP#15163 Feature 營運客人黑名單 （Phase 2）

    }
}
