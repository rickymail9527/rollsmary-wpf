using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingBatchRt : BaseRt {
        [DataMember]
        public int wCompNo { get; set; }

        [DataMember]
        public RollingBatchModel pRollingModel { get; set; }

    }
}