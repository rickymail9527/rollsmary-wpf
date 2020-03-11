using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class ImmediatelyAgentAccountTypeUpDownV4Rt : BaseListRt {

        [DataMember]
        public string pAgentList { get; set; }

        [DataMember]
        public ParamJsonModel pJsonData { get; set; }
    }
    public class ParamJsonModel {
        [DataMember]
        public DateTime pDate { get; set; }
        [DataMember]
        public int TestModel { get; set; }
        [DataMember]
        public string UpdDataSource { get; set; }
        [DataMember]
        public string UpdDataAction { get; set; }
        [DataMember]
        public string UpdDataTableName { get; set; }
        [DataMember]
        public long UpdDataTableRid { get; set; }
        [DataMember]
        public string Remark { get; set; }
        [DataMember]
        public string SysRemark { get; set; }
        [DataMember]
        public long UpdBy { get; set; }
        [DataMember]
        public string ReturnResultSet { get; set; }
    }
}
