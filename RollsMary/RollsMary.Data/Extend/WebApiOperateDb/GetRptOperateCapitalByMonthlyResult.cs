using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.WebApiOperateDbContext {
    public partial class GetRptOperateCapitalByMonthlyResult {
        [DataMember]
        public string wAgentCode_Display { get; set; }
        [DataMember]
        public string wAgentCName { get; set; }

        [DataMember]
        public string wGameSiteName { get; set; }
        [DataMember]
        public string wCapitalCurrCName { get; set; }
        [DataMember]
        public string wIntroducerCode { get; set; }
        [DataMember]
        public string wIntroducerCode_Old { get; set; }
        [DataMember]
        public string wIntroducerCode_Display { get; set; }
        [DataMember]
        public string wIntroducerCName { get; set; }
        [DataMember]
        public string wIntroducerCodeAndCName {
            get {
                return String.Format("{0} ({1})", wIntroducerCode_Display, wIntroducerCName);
            }
            set {

            }
        }
    }
}
