using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetCustomerUCRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pGroup { get; set; }

        [DataMember]
        public string pRollTranNo { get; set; }
    }
}