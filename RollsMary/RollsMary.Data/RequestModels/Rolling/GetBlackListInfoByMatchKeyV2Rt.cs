using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class GetBlackListInfoByMatchKeyV2Rt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public List<BlackListCheckModel> pCheckLst { get; set; }

    }

}
