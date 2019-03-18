using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetTeamRolling_MDMonthlyReportRt : BaseRt {
        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public List<object> pXMLOperate { get; set; }
    }
}
