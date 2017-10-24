using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetCustomerTelbV2Rt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pCustCName { get; set; }

        [DataMember]
        public string pTelbCustomerID { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pTelbSMS { get; set; }

        [DataMember]
        public int? @pTelbAcctVer { get; set; }


    }
}
