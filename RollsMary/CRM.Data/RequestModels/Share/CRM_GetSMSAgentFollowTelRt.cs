using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    public class CRM_GetSMSAgentFollowTelRt : BaseListRt {
        [DataMember]
        public string pSMSType { get; set; }

        [DataMember]
        public long pReferRid { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDepartment { get; set; }

        [DataMember]
        public string pIsMainInCharge { get; set; }
    }
}
