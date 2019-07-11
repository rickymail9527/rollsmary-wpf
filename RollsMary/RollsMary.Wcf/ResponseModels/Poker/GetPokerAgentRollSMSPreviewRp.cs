using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerAgentRollSMSPreviewRp : BaseRp {
        [DataMember]
        public string wResult { get; set; }
    }



}
