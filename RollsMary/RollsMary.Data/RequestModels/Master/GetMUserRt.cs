using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetMUserRt : BaseListRt {

        [DataMember]
        public string pRoleCd { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}