using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMS {
    [DataContract]
    public class SendBaseSunERPSMSResultRp : BaseSMSRp {
        [DataMember]
        public string wResult { get; set; }
    }



}
