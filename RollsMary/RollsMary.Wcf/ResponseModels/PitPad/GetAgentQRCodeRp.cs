using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetAgentQRCodeRp : BaseRp {

        [DataMember]
        public byte[] QRCode { get; set; }
    }
}