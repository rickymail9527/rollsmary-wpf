using System.ComponentModel;

namespace RollsMary.Share.Models {
    public class AgentAccTypeImportModel {
        [Description("戶口")]
        public string AgentCode_Old { get; set; }
        [Description("由層級（舊）")]
        public string AccountType_Org { get; set; }
        [Description("特批至至層級（新）")]
        public string AccountType_New { get; set; }
        [Description("級別延伸時間(月)")]
        public int LevelDate_ExtendMonth { get; set; }
        [Description("會籍延伸日期(月)")]
        public int MemberDate_ExtendMonth { get; set; }
        [Description("特批標示(必填)")]
        public string SpecApprovalTypeTitle { get; set; }
        [Description("備註(必填)")]
        public string Remark { get; set; }
    }
}
