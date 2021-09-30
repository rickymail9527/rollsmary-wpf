using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMDTeamList_MDD_V2Rt : BaseListRt {
        [DataMember]
        public long pUsrRid { get; set; }
        [DataMember]
        public string pYearMonth { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
        [DataMember]
        public string pRole { get; set; }
        [DataMember]
        public int? pPageNum { get; set; }
        [DataMember]
        public int? pPageSize { get; set; }
    }
}
