using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetProcessManualAgentAccountTypeV4Rt : BaseListRt {

        [DataMember]
        public ParamBaseJsonDataModel pBaseJsonData { get; set; }

        [DataMember]
        public ParamJsonDataModel pJsonData { get; set; }
    }
    public class ParamBaseJsonDataModel {
        [DataMember]
        public int TestModel { get; set; }
        [DataMember]
        public string UpdDataSource { get; set; }
        [DataMember]
        public string UpdDataAction { get; set; }
        [DataMember]
        public string SysRemark { get; set; }
        [DataMember]
        public long UpdBy { get; set; }
        [DataMember]
        public string ReturnResultSet { get; set; }

    }
    public class ParamJsonDataModel {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string AccountType_Org { get; set; }
        [DataMember]
        public string AccountType_New { get; set; }
        [DataMember]
        public DateTime? LevelDate_Org { get; set; }
        [DataMember]
        public DateTime? MemberDate_Org { get; set; }
        [DataMember]
        public string LevelDate_Extend_Type { get; set; }
        [DataMember]
        public string LevelDate_New_YearMth { get; set; }
        [DataMember]
        public string MemberDate_Extend_Type { get; set; }

        [DataMember]
        public string MemberDate_New_YearMth { get; set; }
        [DataMember]
        public string SpecApprovalType { get; set; }
        [DataMember]
        public string Remark { get; set; }
    }
}
