
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetRollingCenterSourceHistoryICR_RollingCardRt : BaseListRt {
        [DataMember]
        public string pBatchGuid { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pSourceType { get; set; }



    }
}

