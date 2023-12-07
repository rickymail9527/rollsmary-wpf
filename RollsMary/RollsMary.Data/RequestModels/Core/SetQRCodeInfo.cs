using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class SetQRCodeInfoRt : BaseRt {

 
        [DataMember]
        public string pAgentCode { get; set; }
        [DataMember]
        public string pAgentCName { get; set; }
        [DataMember]
        public string pQRCodeStr { get; set; }
    }
}
