using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class OP_GetUsrSMSTel_ForManageRt : BaseListRt {

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pSMSType { get; set; }

        [DataMember]
        public string pLvlAgentCodeIn { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

       


    }
}