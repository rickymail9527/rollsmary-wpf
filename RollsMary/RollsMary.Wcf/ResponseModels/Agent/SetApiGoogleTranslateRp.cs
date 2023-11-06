using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class SetApiGoogleTranslateRp : BaseRp {
        [DataMember]
        public string wTargetStr { get; set; }
    }
}