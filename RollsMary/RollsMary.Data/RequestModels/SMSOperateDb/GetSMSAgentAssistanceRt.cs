using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetSMSAgentAssistanceRt : BaseSMSRt {

        [DataMember]
        public string pSmsType { get; set; }

        [DataMember]
        public long pReferRid { get; set; }

    }
}