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


    }
}
