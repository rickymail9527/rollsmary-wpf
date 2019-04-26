using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingBatchRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pBatchGuid { get; set; }

        [DataMember]
        public RollingBatchModel pRollingModel { get; set; }

        [DataMember]
        public NationModel pNationModel { get; set; }

    }
}