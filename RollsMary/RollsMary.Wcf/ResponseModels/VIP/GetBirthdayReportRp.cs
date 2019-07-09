using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetBirthdayReportRp : BaseRp {

        [DataMember]
        public byte[] pData { get; set; }
    }
}