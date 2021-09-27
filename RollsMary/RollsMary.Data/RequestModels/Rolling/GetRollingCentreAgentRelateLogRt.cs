using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetRollingCentreAgentRelateLogRt : BaseListRt {

        [DataMember]
        public string pBatchGuid { get; set; }


    }
}