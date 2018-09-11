using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class BaseRt {
        [DataMember]
        public string pToken { get; set; }
    }
}