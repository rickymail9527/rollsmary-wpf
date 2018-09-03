using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetUsrSMSTel_ForManageRt : BaseListRt {
        [DataMember]
        public string pLineGrp;

        [DataMember]
        public string pSMSType;

        [DataMember]
        public string pLvlAgentCodeIn;

        [DataMember]
        public int? pCompNo;
    }
}
