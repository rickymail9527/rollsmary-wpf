using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetCheckIVRRt : BaseRt {

        [DataMember]
        public string pIVRPwd { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCheckAgentCodeIn { get; set; }


        [DataMember]
        public string pPageAgentCodeIn { get; set; }


        [DataMember]
        public string pGuid { get; set; }
    }
}