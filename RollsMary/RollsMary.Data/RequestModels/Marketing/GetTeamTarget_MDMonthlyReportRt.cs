using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetTeamTarget_MDMonthlyReportRt : BaseRt {
        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public List<object> pXMLOperate { get; set; }
    }
}
