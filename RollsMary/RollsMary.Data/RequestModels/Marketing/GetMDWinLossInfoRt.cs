using RollsMary.Share.Models;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    public class GetMDWinLossInfoRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pShowSubLevel { get; set; }
    }
}
