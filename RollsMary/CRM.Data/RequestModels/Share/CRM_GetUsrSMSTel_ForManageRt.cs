using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    public class CRM_GetUsrSMSTel_ForManageRt : BaseRt {
        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pSMSType { get; set; }
        [DataMember]
        public string pLvlAgentCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
