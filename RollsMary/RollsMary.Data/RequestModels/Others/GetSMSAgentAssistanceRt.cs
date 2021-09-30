using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetSMSAgentAssistanceRt {

        [DataMember]
        public string pSmsType { get; set; }

        [DataMember]
        public long pReferRid { get; set; }

    }
}
