using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetAgentWalletTranListRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pTranType { get; set; }
        [DataMember]
        public string pActionType { get; set; }
        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public string pCapitalType { get; set; }
        [DataMember]
        public string pStatus { get; set; }
        [DataMember]
        public string pCurrCode { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }

    }
}
