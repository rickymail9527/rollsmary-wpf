using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetApiGoogleTranslateRt : BaseRt {
        [DataMember]
        public string pSourceStr { get; set; }
        [DataMember]
        public string pTargeLang { get; set; }
    }
}
