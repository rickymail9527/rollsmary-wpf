using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetShiftAuthMUserRt : BaseListRt {

        [DataMember]
        public string pRoleCd { get; set; }

        [DataMember]
        public string pDept { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}