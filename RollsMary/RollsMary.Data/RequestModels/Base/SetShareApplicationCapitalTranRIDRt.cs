using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetShareApplicationCapitalTranRIDRt : BaseRt {
        [DataMember]
        public string pGuid { get; set; }
        [DataMember]
        public long pShareAppRid { get; set; }
        [DataMember]
        public int pMainCompNo { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }
    }
}
