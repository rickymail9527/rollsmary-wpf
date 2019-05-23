using RollsMary.Share.Models;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetRoleProgByUsrIdRt : BaseRt {
        [DataMember]
        public string pUsrId { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pProgCd { get; set; }
    }
}
