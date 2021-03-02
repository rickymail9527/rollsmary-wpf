using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetEliteCustInfoRt : BaseListRt {
        private string __pEliteCodeIn;
        private string __pCardNum;
        private string __pCName;
        private string __pEName;
        private string __pID;
        private string __pPhone;

        [DataMember]
        public string pEliteCodeIn { get { return __pEliteCodeIn ?? ""; } set { __pEliteCodeIn = value; } }

        [DataMember]
        public string pCardNum { get { return __pCardNum ?? ""; } set { __pCardNum = value; } }

        [DataMember]
        public string pCName { get { return __pCName ?? ""; } set { __pCName = value; } }

        [DataMember]
        public string pEName { get { return __pEName ?? ""; } set { __pEName = value; } }

        [DataMember]
        public string pID { get { return __pID ?? ""; } set { __pID = value; } }

        [DataMember]
        public string pPhone { get { return __pPhone ?? ""; } set { __pPhone = value; } }
    }
}