using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetRptGiftRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; } = string.Empty;

        [DataMember]
        public System.DateTime? pDateFrom { get; set; }
        [DataMember]
        public System.DateTime? pDateTo { get; set; }

        [DataMember]
        public long pReqCounterRid { get; set; } = 0;

        [DataMember]
        public string pType { get; set; } = string.Empty;

        [DataMember]
        public string pDeptCd { get; set; } = string.Empty;

        [DataMember]
        public string pReasonCd { get; set; } = string.Empty;

        [DataMember]
        public char pIsReceived { get; set; } = ' ';

        [DataMember]
        public char pStatus { get; set; } = ' ';

        [DataMember]
        public string pLangCd { get; set; }
    }
}
