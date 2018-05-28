using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.IM {
    [DataContract]
    public class EditMessageRt : BaseRt {
        //[DataMember]
        //public long pMessageID { get; set; }
        [DataMember]
        public string pOldMessage { get; set; }
        [DataMember]
        public string pUserID { get; set; }
        [DataMember]
        public string pNewMessage { get; set; }
    }
}
