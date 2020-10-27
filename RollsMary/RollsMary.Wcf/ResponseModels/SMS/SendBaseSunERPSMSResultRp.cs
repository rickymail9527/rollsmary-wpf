using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMS {
    [DataContract]
    public class SendBaseSunERPSMSResultRp : BaseRp {
        [DataMember]
        public string wResult { get; set; }
    }



}
