using System;
using System.Runtime.Serialization;
// 6.7   Get Commission Report (報表-出糧報表)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_ReportCommissionRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string period { get; set; }
        [DataMember]
        public string language { get; set; }
                      
        public SUN_ReportCommissionRt() {
        }
    }
}