using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetRoleRt : BaseListRt {

        [DataMember]
        public string pUserGrp { get; set; }

        [DataMember]
        public string pTitle { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }
    }
}