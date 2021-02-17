using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class CloneRoleAndRoleProgRt : BaseRt {

        [DataMember]
        public long pRoleRID { get; set; }

        [DataMember]
        public string pNewRoleCd { get; set; }

        [DataMember]
        public string pNewTitle { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}