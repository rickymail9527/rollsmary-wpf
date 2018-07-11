using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class GetMD_AgentDataAnalysisRt : BaseListRt {
        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        /// <summary>
        /// Top(Top總數部分),Achieve(業績),PlaceIn(入場),Marker(借貸),Contact(接觸)
        /// </summary>
        [DataMember]
        public string pTabType { get; set; }

        [DataMember]
        public string pRole { get; set; }

        [DataMember]
        public long? pTeamRID { get; set; }
    }
}