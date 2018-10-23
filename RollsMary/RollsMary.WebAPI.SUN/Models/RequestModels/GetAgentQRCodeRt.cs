using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels {
    [DataContract]
    public class GetAgentQRCodeRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pDevice_id { get; set; }
    }
}