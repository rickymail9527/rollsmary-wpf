using RollsMary.Data.DataContext.ReportContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetTeamMemberList_MarketingRp : BaseListRp {
        [DataMember]
        public List<GetTeamMemberList_MarketingResult> wLst { get; set; }
    }
}