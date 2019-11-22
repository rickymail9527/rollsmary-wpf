using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetTeamMemberList_ByDeptCodeRp : BaseListRp {


        [DataMember]
        public List<GetTeamMemberList_ByDeptCodeResult> wLst { get; set; }
    }
}