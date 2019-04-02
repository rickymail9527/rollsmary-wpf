using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class LIMO_SetExpTranUpdateRt {
        [DataMember]
        public long AcsId { get; set; }
        [DataMember]
        public string LimoSysId { get; set; }
        [DataMember]
        public int CompNo { get; set; }
        [DataMember]
        public string Remark { get; set; }
        [DataMember]
        public string ReferenceNo { get; set; }
    }

    [DataContract]
    public class LIMO_ExpTranUpdateModel {
        [DataMember]
        public string wRemark { get; set; }
        [DataMember]
        public string wVoucherNo { get; set; }
    }
}
