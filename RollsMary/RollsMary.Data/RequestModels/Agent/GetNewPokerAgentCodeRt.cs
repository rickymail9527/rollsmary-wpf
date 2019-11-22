using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetNewPokerAgentCodeRt : BaseRt {

        [DataMember]
        public string pUpLvPokerAgentCodeIn { get; set; }

        [DataMember]
        public string pUpLvPokerAgentCode { get; set; }
    }
}