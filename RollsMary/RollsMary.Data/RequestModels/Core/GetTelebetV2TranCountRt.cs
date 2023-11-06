using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetTelebetV2TranCountRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }
    }
}
