using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetLineGrpRt : BaseRt {
        [DataMember]
        public string gbUserId { get; set; }

        [DataMember]
        public string gbFromIPadUserId { get; set; }

    }
}
