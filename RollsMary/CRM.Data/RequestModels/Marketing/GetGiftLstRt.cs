using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetGiftLstRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; } = string.Empty;

        [DataMember]
        public System.DateTime pDate { get; set; }

        [DataMember]
        public int pCompNo { get; set; } = 0;

        [DataMember]
        public string pType { get; set; } = string.Empty;

        [DataMember]
        public string pDeptCd { get; set; } = string.Empty;

        [DataMember]
        public char pStatus { get; set; } = ' ';
    }
}
