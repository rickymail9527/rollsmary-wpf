using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetCFAgentApplicationCountRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }
    }
}
