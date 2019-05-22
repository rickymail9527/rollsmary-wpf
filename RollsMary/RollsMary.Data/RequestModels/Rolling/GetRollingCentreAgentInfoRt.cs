

using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetRollingCentreInfoRt : BaseListRt {

        [DataMember]
        public string pBatchGuid { get; set; }

    }
}

