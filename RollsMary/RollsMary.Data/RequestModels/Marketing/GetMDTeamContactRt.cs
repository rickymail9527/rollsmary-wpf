using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMDTeamContactRt : BaseListRt {

        [DataMember]
        public long? pUsrRid { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        //[DataMember]
        //public string pLineGrp { get; set; }

        //[DataMember]
        //public string pTabType { get; set; }
    }
}
