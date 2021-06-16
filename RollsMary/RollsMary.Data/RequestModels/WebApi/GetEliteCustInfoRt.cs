using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetEliteCustInfoRt : BaseListRt {

        [DataMember]
        public string pEliteCodeIn { get; set; }

        [DataMember]
        public string pCardNum { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pEName { get; set; }

        [DataMember]
        public string pID { get; set; }

        [DataMember]
        public string pPhone { get; set; }
    }
}