using RollsMary.Data.DataContext.ReportContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetTeamListByUsrIdRp : BaseListRp {
        [DataMember]
        public List<GetTeamListByUsrIdResult> wLst { get; set; }
    }
}