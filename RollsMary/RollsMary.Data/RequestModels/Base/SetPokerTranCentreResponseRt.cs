using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetPokerTranCentreResponseRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }
        [DataMember]
        public string pUUID { get; set; }
        [DataMember]
        public string pRecType { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pCardCode { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }
    }
}
