using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class SendSunERPSMSResultRp : BaseRp {
        [DataMember]
        public string wResult { get; set; }
    }



}
