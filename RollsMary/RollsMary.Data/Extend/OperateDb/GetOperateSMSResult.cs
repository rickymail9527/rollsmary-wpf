using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {
    public partial class GetOperateSMSResult {

        [DataMember]
        public string wAgentCode { get; set; }

        [DataMember]
        public string wAgentCName { get; set; }
        [DataMember]
        public string wTelSMS { get; set; }
        [DataMember]
        public string wUserName { get; set; }
        [DataMember]
        public string wAgentCode_Display { get; set; }
    }
}
