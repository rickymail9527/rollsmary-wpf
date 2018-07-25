using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class EditMessageRt : BaseRt {

        [DataMember]
        public string pOldMessage { get; set; }
        [DataMember]
        public string pUserID { get; set; }
        [DataMember]
        public string pNewMessage { get; set; }
    }
}
