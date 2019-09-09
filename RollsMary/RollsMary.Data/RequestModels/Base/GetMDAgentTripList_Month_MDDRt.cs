using System;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetMDAgentTripList_Month_MDDRt : BaseListRt {
        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public DateTime? pCurrDate { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public long? pUsrRid { get; set; }

        [DataMember]
        public string pConditionYearMth { get; set; }

        [DataMember]
        public XElement pSearchXML { get; set; }

        [DataMember]
        public string pRole { get; set; }

        [DataMember]
        public long? pTeamRID { get; set; }
    }
}