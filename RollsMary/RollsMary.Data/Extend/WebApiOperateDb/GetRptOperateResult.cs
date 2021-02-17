using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.WebApiOperateDbContext {
    public partial class GetRptOperateResult {

        [DataMember]
        public string wGameSiteName { get; set; }

        [DataMember]
        public string wAgentCode_Display { get; set; }

        [DataMember]
        public string wAgentCode { get; set; }

        [DataMember]
        public string wAgentCName { get; set; }

        [DataMember]
        public string wUpdByCName { get; set; }
    }
}
