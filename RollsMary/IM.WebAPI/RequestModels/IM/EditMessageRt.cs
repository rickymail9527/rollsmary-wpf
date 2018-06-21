using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class EditMessageRt {

        [DataMember]
        public string pOldMessage { get; set; }
        [DataMember]
        public string pUserID { get; set; }
        [DataMember]
        public string pNewMessage { get; set; }
    }
}
