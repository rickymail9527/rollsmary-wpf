using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetTeamLst_ByUsrRt : BaseListRt {
        [DataMember]
        public long pUsrRID { get; set; }

        [DataMember]
        public long pDeptRID { get; set; }

        [DataMember]
        public char pInTeam { get; set; }

    }
}
